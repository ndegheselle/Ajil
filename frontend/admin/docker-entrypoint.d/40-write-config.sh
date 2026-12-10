#!/bin/sh
# Writes config.js, which index.html loads before the app: the one setting that differs between
# environments, read when the container starts rather than compiled into the bundle. So the same
# image runs on every environment, and changing the API domain needs a restart, not a rebuild.
#
# Run by the base image's entrypoint, which runs everything in /docker-entrypoint.d/ before
# starting nginx, and stops the container if a script fails.
set -eu

: "${API_URL:?API_URL is not set — see backend/compose.yml}"

printf 'window.runtimeConfig = { apiUrl: "%s" };\n' "$API_URL" > /usr/share/nginx/html/config.js
echo "$0: API_URL=$API_URL"
