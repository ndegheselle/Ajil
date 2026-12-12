#!/bin/sh
# Writes the redirects, from two space-separated lists of from=to pairs:
#
#   REDIRECT_HOSTS    one hostname to another:          lubriciel.ovh=app.lubriciel.ovh
#   REDIRECT_DOMAINS  a domain and every name under it  staging.weareajil.fr=staging.weareajil.com
#                     to the same name under another:   (api.staging.weareajil.fr goes to
#                                                         api.staging.weareajil.com)
#
# A hostname in REDIRECT_HOSTS wins over a domain of REDIRECT_DOMAINS that holds it: nginx tries
# exact names before patterns. Every redirect is a 308, which keeps the path, the query and the
# method. kamal-proxy only sends this container the hostnames of
# backend/kamal/redirect.<environment>.yml, so a name needs to be listed there too.
#
# Any other hostname, kamal-proxy's health check included, reaches the default server: /up
# answers 200, the rest 404.
set -eu

conf=/etc/nginx/conf.d/redirect.conf

cat > "$conf" <<'CONF'
server {
    listen 80 default_server;
    server_name _;

    location = /up {
        access_log off;
        return 200;
    }

    location / {
        return 404;
    }
}
CONF

# A rule is from=to, both plain hostnames.
check() {
    case "$1" in
        *=*=* | =* | *= | *[!A-Za-z0-9.=-]*)
            echo "$0: '$1' in $2 is not from=to, two hostnames" >&2
            exit 1
            ;;
        *=*) ;;
        *)
            echo "$0: '$1' in $2 is not from=to, two hostnames" >&2
            exit 1
            ;;
    esac
}

for rule in ${REDIRECT_HOSTS:-}; do
    check "$rule" REDIRECT_HOSTS
    from="${rule%%=*}" to="${rule#*=}"
    printf 'server {\n    listen 80;\n    server_name %s;\n    return 308 https://%s$request_uri;\n}\n' \
        "$from" "$to" >> "$conf"
    echo "$0: $from redirects to $to"
done

for rule in ${REDIRECT_DOMAINS:-}; do
    check "$rule" REDIRECT_DOMAINS
    from="${rule%%=*}" to="${rule#*=}"
    pattern="$(printf '%s' "$from" | sed 's/\./\\./g')"
    printf 'server {\n    listen 80;\n    server_name "~^(?<sub>.+\\.)?%s$";\n    return 308 https://${sub}%s$request_uri;\n}\n' \
        "$pattern" "$to" >> "$conf"
    echo "$0: $from and the names under it redirect to $to"
done
