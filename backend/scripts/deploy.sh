#!/bin/sh
# Deploys one version to one environment with Kamal: the services named, the api first, then the
# redirects. Run by the deploy workflow (.github/workflows/deploy.yml), or by hand on a machine
# with Kamal, from a checkout that has the tag (docs/deploying/deploying.md):
#
#   sh scripts/deploy.sh staging v1.4.0                 # the api, the back office and the app
#   sh scripts/deploy.sh production v1.4.0 admin app    # only those two
#
# It needs DEPLOY_HOST and DEPLOY_USER, the server and the user Kamal connects as over SSH, and
# KAMAL_REGISTRY_PASSWORD, a token that reads the images from GHCR.
#
# The images are built by the deploy workflow, never here: a version it has not built yet fails
# the pull, and nothing has been touched by then. Kamal deploys them by their version tag, so
# `kamal app version` names the version a service runs, and each container reads it from
# KAMAL_VERSION. The api is stopped while pb_data is backed up and while the new one starts, so
# that two PocketBase never write the same database: those seconds are the only downtime. If its
# deploy fails, the previous api is started again. The back office, the clients' app and the
# redirects switch over without downtime. The redirects are deployed every time, whatever else
# is, so their hostnames always match the config of the version deployed.
set -eu

cd "$(dirname "$0")/.."

usage='usage: deploy.sh <production|staging> <vX.Y.Z> [api] [admin] [app]'
environment="${1:?$usage}"
version="${2:?$usage}"
shift 2
services="${*:-api admin app}"

if ! printf '%s' "$version" | grep -Eq '^v[0-9]+\.[0-9]+\.[0-9]+$'; then
    echo "$version is not a version: deploy a vX.Y.Z tag." >&2
    exit 1
fi
if ! git rev-parse --verify --quiet "refs/tags/$version^{commit}" > /dev/null; then
    echo "There is no tag $version here: git fetch --tags, or push it first." >&2
    exit 1
fi
for service in $services; do
    case "$service" in
        api | admin | app) ;;
        *) echo "$service is not a service: api, admin or app. $usage" >&2; exit 1 ;;
    esac
done

deploys() {
    case " $services " in *" $1 "*) return 0 ;; *) return 1 ;; esac
}

kamal_() {
    service="$1"
    shift
    kamal "$@" -c "kamal/$service.yml" -d "$environment" --version "$version"
}

echo "==> Deploying $version to $environment: $services, and the redirects"

echo "==> Pulling the images"
for service in $services redirect; do
    kamal_ "$service" build pull
done

# Started once per server and shared by every service and environment. Its first start also
# creates the kamal network that the backup below runs on.
echo "==> Making sure kamal-proxy is running"
kamal_ api proxy boot

if deploys api; then
    # Empty on the first deploy, when there is nothing to go back to.
    previous="$(kamal_ api app version --quiet 2>/dev/null | sed -n '/./{p;q}')" || previous=""

    # A first deploy has no backup: `app exec` reads the env file that only a deploy writes on the
    # server. A pb_data moved in from elsewhere is backed up by the move (first-setup.md).
    backup() {
        [ -z "$previous" ] && return 0
        kamal_ api app exec 'sh /app/backup.sh'
    }

    echo "==> Stopping the api and backing up pb_data"
    kamal_ api app stop
    if ! backup || ! kamal_ api deploy --skip-push; then
        if [ -n "$previous" ]; then
            echo "==> The api did not deploy: starting $previous again"
            kamal rollback "$previous" -c kamal/api.yml -d "$environment"
        fi
        exit 1
    fi
fi

if deploys admin; then
    echo "==> Deploying the back office"
    kamal_ admin deploy --skip-push
fi

if deploys app; then
    echo "==> Deploying the clients' app"
    kamal_ app deploy --skip-push
fi

# Last: kamal-proxy gives a hostname to one service only, and a version from before redirect.yml
# has the app holding the bare domain until the app is deployed again.
echo "==> Deploying the redirects"
kamal_ redirect deploy --skip-push
