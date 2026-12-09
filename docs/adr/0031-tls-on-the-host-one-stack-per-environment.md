# 0031. TLS is Caddy's, on the host, and each environment is a stack of its own

Status: Accepted.

## Context

The server ran one compose stack whose nginx held ports 80 and 443, terminated TLS, and shared
its certificates with a certbot container. A second environment on the same server, a staging
copy with its own domains and its own data, could not run beside it: only one process can hold
a port, the compose project and the container names were fixed, and `deploy.sh` only knew the
`production` branch.

## Decision

**Caddy, installed on the host, holds ports 80 and 443** for every environment. It gets and
renews the certificates and redirects HTTP to HTTPS. Its config, `/etc/caddy/Caddyfile`, has one
block per environment: that environment's hostnames, forwarded to its port
([backend/edge/Caddyfile.example](../../backend/edge/Caddyfile.example)).

**An environment is a checkout with its own `backend/.env`.** `ENVIRONMENT` is the branch it
deploys from, `COMPOSE_PROJECT_NAME` (`aventurette-${ENVIRONMENT}`) the name of its stack, and
`HTTP_PORT` where its nginx listens, on `127.0.0.1` only. The project name is in `.env` rather
than in `compose.yml`'s `name:`, because Compose does not substitute variables there in every
version. The stack's nginx keeps routing by hostname, over plain HTTP,
and trusts the visitor address Caddy sends, because nothing else can reach it.

**The deploy workflow deploys the branch it was pushed to**, with the secrets of the GitHub
environment named like it, so each environment has its own deploy key, pinned to its own
checkout's `deploy.sh`.

Caddy rather than a host nginx: it needs no certbot, no first-certificate step and no reload
loop, and SSE and large uploads pass through it without settings.

## Consequences

- An environment is added without touching the others: DNS, a checkout, a `.env`, a block in
  the Caddyfile, a GitHub environment ([first-setup.md, step 12](../deploying/first-setup.md#12-another-environment-on-the-same-server)).
- The Caddyfile lives on the server, not in git; the repository only holds an example. Its
  hostnames repeat those of each `.env`, and nothing checks that they agree.
- Each environment's stack sits on one port. Two `.env` with the same `COMPOSE_PROJECT_NAME`
  replace each other's containers, and two with the same `HTTP_PORT` cannot both start. Nothing
  enforces it: a `.env` without `COMPOSE_PROJECT_NAME` is named after its folder, `backend`, like
  every other checkout's.
- The environments share the server's memory and CPU; the workflow runs one deploy at a time so
  two builds never overlap.
