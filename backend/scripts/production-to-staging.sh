#!/bin/sh
# Replaces staging's data with production's, anonymised. By hand, from backend/, on a machine set
# up for Kamal as in docs/deploying/deploying.md (DEPLOY_HOST, DEPLOY_USER, KAMAL_REGISTRY_PASSWORD):
#
#   sh scripts/production-to-staging.sh
#   sh scripts/production-to-staging.sh --keep-email someone@weareajil.com
#
# Production is not touched: the copy is the newest archive a production deploy left in
# /var/lib/ajil/production/backups, so it holds the data as of that deploy. Staging is stopped,
# backed up, replaced, scrubbed by `pocketbase scrub-for-staging` (backend/api/scrub.go), then
# started again on the version it ran, which applies its migrations that production lacks.
#
# The scrub anonymises every user but the admins and the --keep-email ones, ends every session,
# points Settings > Application at staging's API and keeps staging's backups off production's S3.
# Production's superusers and SMTP server come along: staging's own are in the backup taken first.
#
# If anything fails once the copy is restored, staging is left stopped: started unscrubbed, it
# would hold real users' emails. The message says how to put staging's own data back.
set -eu

cd "$(dirname "$0")/.."

keep_emails=""
while [ $# -gt 0 ]; do
    case "$1" in
        --keep-email) keep_emails="$keep_emails --keep-email ${2:?--keep-email needs an email}"; shift 2 ;;
        *) echo "usage: production-to-staging.sh [--keep-email <email>]..." >&2; exit 2 ;;
    esac
done

staging() {
    command="$1"
    shift
    kamal "$command" "$@" -c kamal/api.yml -d staging
}

# Staging's API URL, as Settings > Application expects it: the host kamal-proxy serves it on.
api_url="https://$(sed -n 's/^ *host: *//p' kamal/api.staging.yml)"

version="$(staging app version --quiet 2>/dev/null | sed -n '/./{p;q}')" || version=""
[ -n "$version" ] || { echo "Staging runs no api: deploy it once first." >&2; exit 1; }
image="ghcr.io/ndegheselle/ajil-api:$version"

echo "==> Copying production to staging ($api_url, version $version)"

echo "==> Stopping staging's api and backing it up"
staging app stop
if ! staging_backup="$(staging app exec --version "$version" 'sh /app/backup.sh' | grep -o 'pb_data-[0-9-]*\.tar\.gz' | head -n 1)" \
    || [ -z "$staging_backup" ]; then
    echo "==> The backup of staging failed: starting it again, unchanged" >&2
    staging app start --version "$version"
    exit 1
fi
echo "    staging's own data is in $staging_backup"

# On the server, in a container of the api image, so that root writes into the root-owned
# backups folders without sudo. The archive is copied under a name backup.sh does not rotate.
echo "==> Copying production's newest archive into staging's backups"
copy='latest="$(ls -1t /ajil/production/backups/pb_data-*.tar.gz | head -n 1)" &&
      cp "$latest" "/ajil/staging/backups/production-$(basename "$latest")" &&
      echo "copied production-$(basename "$latest")"'
if ! archive="$(staging server exec "docker run --rm -v /var/lib/ajil:/ajil --entrypoint sh $image -c '$copy'" \
        | grep -o 'production-pb_data-[0-9-]*\.tar\.gz' | head -n 1)" \
    || [ -z "$archive" ]; then
    echo "==> No production archive could be copied: starting staging again, unchanged" >&2
    staging app start --version "$version"
    exit 1
fi
echo "    from $archive"

stranded() {
    cat >&2 <<EOF
==> $1. Staging is left stopped. To put its own data back, from backend/:

    kamal app exec -c kamal/api.yml -d staging --version $version 'sh /app/restore.sh $staging_backup'
    kamal app start -c kamal/api.yml -d staging --version $version
EOF
    exit 1
}

echo "==> Restoring it in staging"
staging app exec --version "$version" "sh /app/restore.sh $archive" || stranded "The restore failed"

echo "==> Scrubbing it"
staging app exec --version "$version" "./pocketbase scrub-for-staging --app-url $api_url$keep_emails" \
    || stranded "The scrub failed"

staging app exec --version "$version" "rm /backups/$archive" || echo "    could not remove $archive, remove it by hand"

echo "==> Starting staging's api"
staging app start --version "$version"
echo "==> Staging holds production's data from $archive, anonymised"
