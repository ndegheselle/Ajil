#!/bin/sh
# Writes config.js, which index.html loads before the app: what differs between environments and
# deploys, read when the container starts rather than compiled into the bundle. So the same image
# runs on every environment, and changing the API domain needs a restart, not a rebuild.
#
# apiUrl is the API to call. version is the tag Kamal deployed (KAMAL_VERSION, which Kamal sets in
# every container it starts), commit the one the image was built from (APP_COMMIT, set by the
# Dockerfile from the deploy workflow's build). Both are empty outside a deploy, as under
# backend/compose.yml, and the app then shows none (ADR 0039).
#
# Run by the base image's entrypoint, which runs everything in /docker-entrypoint.d/ before
# starting nginx, and stops the container if a script fails.
set -eu

: "${API_URL:?API_URL is not set — see backend/compose.yml}"
version="${KAMAL_VERSION:-}"
commit="${APP_COMMIT:-}"

printf 'window.runtimeConfig = { apiUrl: "%s", version: "%s", commit: "%s" };\n' \
    "$API_URL" "$version" "$commit" > /usr/share/nginx/html/config.js
echo "$0: API_URL=$API_URL version=$version commit=$commit"
