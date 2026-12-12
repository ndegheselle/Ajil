# 0031. Kamal deploys each service, behind kamal-proxy

Status: Accepted.

## Context

A server runs several environments side by side, production and a staging copy, each with its
own domains and its own data. CI builds the images, and the server only pulls them
([0032](0032-images-are-built-by-ci-and-pulled-from-ghcr.md)).

Until now, Caddy, installed on the host, held ports 80 and 443 and the certificates for every
environment. Behind it, each environment was a compose stack with its own nginx, which routed by
hostname on a port of its own on `127.0.0.1`. Each environment also had a git checkout of the
repository on the server, kept only for four files: `compose.yml`, `.env`, `deploy.sh` and
`backup.sh`. So a new server needed git credentials for a private repository, which the setup
never covered. It also needed a GitHub token for GHCR, which expired. An environment's config was
spread over its `.env` and Caddy's `/etc/caddy/Caddyfile`, which was not in git, and nothing
checked that the two agreed.

## Decision

**Kamal deploys the images, from the machine that runs the deploy.** That is the deploy
workflow, or anyone's machine with Kamal. Each image is a Kamal service with its own config:
`backend/kamal/api.yml`, `admin.yml`, `app.yml` and `redirect.yml`. They share the server, the SSH user and the
registry through `kamal/shared.yml`. Each environment is a Kamal destination, so every service
has one file per environment, `<service>.<environment>.yml`, holding its hostnames.

**kamal-proxy replaces Caddy and nginx.** It holds ports 80 and 443 for every service and
environment on the server, gets the certificates from Let's Encrypt, and routes by hostname to
the containers.

**Redirects are a service of their own.** Kamal does not expose kamal-proxy's canonical-host
redirect, so `redirect.yml` deploys a bare nginx (`backend/redirect/`) that holds every hostname
that only redirects: the bare domain to the app, and a second domain, name for name, to the
canonical one. Its rules come from its environment. The redirect used to live in the app's nginx,
which then had to know every other domain, and could only send them all to itself.

**The server holds no checkout, only data.** Each environment's state is
`/var/lib/ajil/<environment>/pb_data`, with its backups beside it in `backups/`. Kamal logs the
server in to GHCR at each deploy, with the deploy job's own token.

**`scripts/deploy.sh` runs on the deploying machine.** It pulls all the images first, then
stops the api, backs up `pb_data` in a container of the new api image (`/app/backup.sh`), and
deploys it. If that fails, it starts the previous api again. Then it deploys the back office,
the clients' app and the redirects.

The api is stopped before its new container starts, unlike Kamal's default deploy, which starts
the new container while the old one still serves. Two PocketBase on one database are not
supported, and the backup needs SQLite to have no write in flight. The back office and the app
are static files and use Kamal's default, so they switch over without downtime, like the
redirects.

Kamal rather than Docker Swarm, which would also have let compose deploy from CI. Swarm cannot
publish a port on `127.0.0.1`, so it would have needed its own edge proxy configured by hand.
Kamal comes with one. Rather than a platform such as Coolify or Dokku, because those are one more
service to run and keep up to date on the server.

## Consequences

- A new server needs Docker and a user in the `docker` group, and nothing else: no git, no
  token, no Caddy ([first-setup.md](../deploying/first-setup.md)).
- Everything about an environment is in git except the server's address and user, which the
  deploy reads from `DEPLOY_HOST` and `DEPLOY_USER`.
- The deploy key cannot be pinned to one script, as it was to `deploy.sh`. Kamal runs `docker`
  commands over SSH, so the key can do anything its user can, and a user in the `docker` group is
  as good as root. Only the GitHub environments' secrets hold it.
- A deploy by hand needs Kamal and a GitHub token with `read:packages` on that machine, not on
  the server.
- Every Kamal command names its environment with `-d`, from `backend/`, because the configs read
  `kamal/shared.yml` and each other relative to it.
- Kamal checks that an image has the label `service=<its service>`. The workflow sets it, so
  images built before this decision cannot be deployed, nor rolled back to.
- Kamal keeps the last five containers and images of each service and prunes the rest, which
  `deploy.sh` used to do.
- The api's hostname is written once per environment, in `api.<environment>.yml`. The admin and
  app configs read it from there for `API_URL`. The other hostnames are each in their own file.
- `compose.yml` is now only a local smoke test of the images, the redirect's excepted.
- kamal-proxy gives a hostname to one service only. Rolling back to a version from before
  `redirect.yml`, whose app claims the bare domain, needs the redirect service removed first
  ([deploying.md](../deploying/deploying.md#roll-back)).
