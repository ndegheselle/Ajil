# Redirects hostnames that are not served themselves: a bare domain to the app, another domain to
# the canonical one. Its rules come from its environment (docker-entrypoint.d/), so one image runs
# on every environment. Configured in backend/kamal/redirect.yml.
#
#   docker build -t ajil-redirect backend/redirect
#
# Reached only through kamal-proxy, which terminates TLS and gets a certificate for every
# hostname listed in backend/kamal/redirect.<environment>.yml, so no TLS and no port published.
FROM nginx:alpine

RUN rm -f /etc/nginx/conf.d/default.conf

# Writes the nginx config from REDIRECT_HOSTS and REDIRECT_DOMAINS. The base image's entrypoint
# runs everything in here before starting nginx.
COPY --chmod=755 docker-entrypoint.d/ /docker-entrypoint.d/

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
