#!/bin/sh
# Deploys this checkout's environment: checks out the head of the branch named like it
# (ENVIRONMENT in .env), builds, backs up, restarts.
#
# Run by the deploy workflow (.github/workflows/deploy.yml) over SSH, or by hand on the server:
#
#   sh ~/Aventurette-web/backend/scripts/deploy.sh
#
# Images are built while the current version is still serving, so the only downtime is the
# backup and the restart. If any step fails the script stops and the running version stays up.
set -eu

# Everything is inside a function so the shell has read the whole file before the checkout
# below replaces it with the new version.
main() {
    cd "$(dirname "$0")/.."

    # The same file compose reads, so the environment is never named twice.
    . ./.env
    branch="${ENVIRONMENT:?set ENVIRONMENT in .env, see .env.example}"

    echo "==> Checking out origin/$branch"
    git fetch origin "$branch"
    git checkout -f -B "$branch" "origin/$branch"
    git log -1 --format='    %h %s'

    echo "==> Building images"
    docker compose build

    echo "==> Backing up pb_data"
    sh scripts/backup.sh

    # Recreates only the containers whose image changed. Migrations run as the api starts.
    # --remove-orphans stops a container whose service was removed or renamed in compose.yml.
    echo "==> Starting the new version"
    docker compose up -d --remove-orphans

    # Each build leaves the previous images dangling.
    docker image prune -f

    docker compose ps
}

main "$@"
exit
