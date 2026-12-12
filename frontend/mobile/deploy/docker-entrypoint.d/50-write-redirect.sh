#!/bin/sh
# Redirects REDIRECT_FROM, the bare domain, to REDIRECT_TO, the app's own address. kamal-proxy
# sends both hostnames to this container (backend/kamal/app.<environment>.yml) and cannot redirect
# one to the other itself, so this nginx does.
#
# Run by the base image's entrypoint, like 40-write-config.sh. Without REDIRECT_FROM, as in the
# local smoke test (backend/compose.yml), nothing is written and every hostname gets the app.
set -eu

[ -n "${REDIRECT_FROM:-}" ] || exit 0
: "${REDIRECT_TO:?REDIRECT_TO is not set — see backend/kamal/app.yml}"

# After default.conf, so the app stays the default server: the proxy's health check, which
# names no hostname of the app, still gets the app.
cat > /etc/nginx/conf.d/redirect.conf <<CONF
server {
    listen 80;
    server_name $REDIRECT_FROM;
    return 301 $REDIRECT_TO\$request_uri;
}
CONF
echo "$0: $REDIRECT_FROM redirects to $REDIRECT_TO"
