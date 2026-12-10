#!/bin/sh
# Deploys a commit to this checkout's environment: checks it out, pulls its images from GHCR,
# backs up, restarts.
#
# Run by the deploy workflow (.github/workflows/deploy.yml) over SSH, which sends the commit it
# built as the command; the key's authorized_keys entry runs this script instead, and the commit
# reaches it as SSH_ORIGINAL_COMMAND. Or by hand on the server, with a tag, a commit or nothing,
# which means the head of the branch named like the environment (ENVIRONMENT in .env):
#
#   sh ~/Aventurette-web/backend/scripts/deploy.sh v1.4.0
#   sh ~/Aventurette-staging/backend/scripts/deploy.sh
#
# The images are built by the deploy workflow, never here: a commit it has not built yet fails
# the pull. They are pulled while the current version is still serving, so the only downtime is
# the backup and the restart. If any step fails the script stops and the running version stays up.
set -eu

# Everything is inside a function so the shell has read the whole file before the checkout
# below replaces it with the new version.
main() {
    cd "$(dirname "$0")/.."

    # The same file compose reads, so the environment is never named twice.
    . ./.env
    environment="${ENVIRONMENT:?set ENVIRONMENT in .env, see .env.example}"

    # Over SSH, a full commit id and nothing else: it is the one string the deploy key can send.
    if [ -n "${SSH_ORIGINAL_COMMAND:-}" ]; then
        target="$SSH_ORIGINAL_COMMAND"
        case "$target" in
            *[!0-9a-f]*) echo "not a commit id: $target" >&2; exit 1 ;;
        esac
        [ "${#target}" -eq 40 ] || { echo "not a commit id: $target" >&2; exit 1; }
    else
        target="${1:-origin/$environment}"
    fi

    echo "==> Checking out $target"
    git fetch --tags --force origin
    git checkout -f --detach "$target"
    git log -1 --format='    %h %s%d'

    # Names the images in compose.yml: they are tagged with the commit that built them.
    VERSION="$(git rev-parse HEAD)"
    export VERSION

    echo "==> Pulling images"
    docker compose pull

    echo "==> Backing up pb_data"
    sh scripts/backup.sh

    # Recreates only the containers whose image changed. Migrations run as the api starts.
    # --remove-orphans stops a container whose service was removed or renamed in compose.yml.
    echo "==> Starting the new version"
    docker compose up -d --remove-orphans --no-build

    # Remembered in .env, which compose reads, so a compose command run by hand afterwards (a
    # backup, a restart) uses the images that are running rather than building its own.
    sed -i '/^VERSION=/d' .env
    echo "VERSION=$VERSION" >> .env

    # The images no container uses any more, the previous version's included. Only this
    # repository's: the label is set by the deploy workflow. Rolling back pulls them again.
    docker image prune -af --filter "label=org.opencontainers.image.source=https://github.com/ndegheselle/Aventurette-web"

    docker compose ps
}

main "$@"
exit
