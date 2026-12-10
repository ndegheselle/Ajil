# Aventurette

Ajil — the clients' Flutter app in `frontend/mobile/`, the back office in `frontend/admin/` (an npm
workspace rooted in `frontend/`, on top of three `frontend/packages/`), and a PocketBase backend
in `backend/api/` that both talk to.

| | |
|---|---|
| [docs/business/](docs/business/README.md) | what the clients' app does, screen by screen, whatever it is built with |
| [docs/architecture.md](docs/architecture.md) | how the parts talk, and how to change the mobile app's technology |
| [docs/adr/](docs/adr/README.md) | why it is that way — one file per decision |
| [docs/testing.md](docs/testing.md) | how to test any of it |
| [docs/analyses/](docs/analyses/) | pending analyses: [docs vs standards](docs/analyses/documentation-vs-standards.md), [mobile logic/UI](docs/analyses/mobile-logic-ui-separation.md), [mobile i18n](docs/analyses/mobile-i18n.md) |
| [docs/deploying/first-setup.md](docs/deploying/first-setup.md) | putting it on a fresh server |
| [docs/deploying/deploying.md](docs/deploying/deploying.md) | deploying a new version |
| [docs/resources/resources.md](docs/resources/resources.md) | where the design, servers and services are |
| [CLAUDE.md](CLAUDE.md) | where code goes, and the conventions to follow |
| [frontend/mobile/](frontend/mobile/README.md), [core](frontend/packages/core/README.md), [pocketbase](frontend/packages/pocketbase/README.md), [ui](frontend/packages/ui/README.md) | the mobile app and each shared package |
| [branding/ajil.svg](branding/ajil.svg) | the app's icon, shared by both apps: change it there, then run `branding/render-icons.sh` (needs ImageMagick 7) to update every copy |

Live at [app.lubriciel.ovh](https://app.lubriciel.ovh) (the clients' app, built for the web) and
[admin.lubriciel.ovh](https://admin.lubriciel.ovh) (the back office), with the API on
[api.lubriciel.ovh](https://api.lubriciel.ovh). The bare [lubriciel.ovh](https://lubriciel.ovh)
redirects to the clients' app.

# First setup

## Setup

Get the app. The `chapelure` library used to be a git submodule and is now a workspace
package, so no `--recurse-submodules` is needed:

```bash
git clone https://github.com/ndegheselle/Aventurette-web.git
```

Install once from `frontend/` — the workspace owns the lockfile, so do not run
`npm install` inside `frontend/admin/`:

```bash
cd Aventurette-web/frontend && npm install
```

Create the dev server's env file. This one points at a local PocketBase; the deployed domain
lives in `backend/.env` instead (see below):

```bash
cp frontend/admin/.env.example frontend/admin/.env
```

## Develop

From `frontend/`:

```bash
npm run dev            # dev server
npm run build          # typecheck (app, packages and specs) and build
npm run test           # the test suite
npm run test:watch     # the suite, while working
npm run lint:arch      # architecture boundaries
npm run check          # all three — what CI runs
```

The API runs separately, from `backend/api/` — see [backend/api/readme.md](backend/api/readme.md).

## The mobile app

Flutter 3.50 or later. From `frontend/mobile/`, once:

```bash
flutter pub get
```

Then, against a PocketBase running locally:

```bash
flutter run -d chrome --dart-define=API_URL=http://127.0.0.1:8090
```

Or in a Windows window, which needs Visual Studio with the *Desktop development with C++* workload:

```bash
flutter run -d windows --dart-define=API_URL=http://127.0.0.1:8090
```

Or on Android, which needs Android Studio with an SDK and an emulator (or a phone with USB
debugging). The emulator reaches the computer at `10.0.2.2`; a phone needs the computer's
address on the local network, with PocketBase started on `--http=0.0.0.0:8090`. `flutter devices`
lists the device id; the first emulator is `emulator-5554`:

```bash
flutter run -d emulator-5554 --dart-define=API_URL=http://10.0.2.2:8090
```

Plain `http` is only allowed in debug builds; a release build needs an `https` API.

```bash
dart run tool/check_architecture.dart && flutter analyze && flutter test
```

How it is built: [docs/architecture.md](docs/architecture.md#the-mobile-app). What it does:
[docs/business/](docs/business/README.md).

# Deploy

**Setting up a new server: follow [docs/deploying/first-setup.md](docs/deploying/first-setup.md).** It goes from a bare VPS
to a working HTTPS site, and adds a second environment beside the first. What follows is the
summary and the day-to-day commands, all run from `backend/`.

## The stack

A server runs Caddy on the host, which holds ports 80 and 443 and the certificates, and one
stack per environment behind it ([ADR 0031](docs/adr/0031-tls-on-the-host-one-stack-per-environment.md)).
Each environment is its own checkout, with its own `backend/.env` and `backend/api/pb_data`.

`backend/compose.yml` runs four containers on one internal network. Only `nginx` publishes a port,
on `127.0.0.1`, so neither app nor PocketBase is reachable from the internet except through Caddy
and it:

| Service | Built from | Served on | Role |
|---|---|---|---|
| `nginx` | `backend/nginx/Dockerfile` | every domain | routing by hostname, on `127.0.0.1:HTTP_PORT` |
| `app` | `frontend/mobile/Dockerfile` | `APP_DOMAIN` | the Flutter app's web build, on the internal network only |
| `admin` | `frontend/admin/Dockerfile` | `ADMIN_DOMAIN` | the back office's built SPA, on the internal network only |
| `api` | `backend/api/Dockerfile` | `API_DOMAIN` | PocketBase, compiled from `backend/api/` |

`DOMAIN` itself redirects to `APP_DOMAIN`. The manager app of
[ADR 0025](docs/adr/0025-structures-are-managed-in-a-web-app.md) is not part of the stack yet.

## Configuration

One file per environment, `backend/.env`, holds everything specific to it:

```bash
cp .env.example .env
```

```
ENVIRONMENT=production
COMPOSE_PROJECT_NAME=aventurette-${ENVIRONMENT}
HTTP_PORT=8080
DOMAIN=lubriciel.ovh
APP_DOMAIN=app.lubriciel.ovh
ADMIN_DOMAIN=admin.lubriciel.ovh
API_DOMAIN=api.lubriciel.ovh
```

`ENVIRONMENT` names the GitHub environment and, for staging, the branch it deploys from, `COMPOSE_PROJECT_NAME` the name of its
stack; both, and `HTTP_PORT`, must be unique on the server. The domains are substituted into
`backend/nginx/templates/*.template` when the nginx container starts, and are repeated only in
the host's `/etc/caddy/Caddyfile` ([example](backend/edge/Caddyfile.example)). `API_DOMAIN` also becomes the
`API_URL` that the back office and the clients' app read from `/config.js`, which each of their
containers writes when it starts. The images name no environment, so changing the API domain
needs a restart of both, not a rebuild:

```bash
docker compose up -d app admin
```

> `frontend/admin/.env` is a different file, for the local dev server only. It is kept out of the
> Docker build context so a localhost value can never end up in a production bundle.

## Deploy an update

Push a version tag for production, the `staging` branch for staging. CI builds the images, pushes
them to GHCR, and the server pulls them
([ADR 0032](docs/adr/0032-images-are-built-by-ci-and-pulled-from-ghcr.md),
[ADR 0033](docs/adr/0033-production-deploys-from-version-tags.md)):

```bash
git tag v1.4.0 && git push origin v1.4.0
```

Rolling back and deploying by hand are in [docs/deploying/deploying.md](docs/deploying/deploying.md).
The one thing that holds state, `backend/api/pb_data`, is a host directory, so no new image can
lose it.

## HTTPS

Caddy, installed on the host, gets a certificate for every hostname in `/etc/caddy/Caddyfile`,
renews it, and redirects HTTP to HTTPS. After adding a hostname or an environment there:

```bash
sudo systemctl reload caddy
```

# Debug

Check what is running, and what it said:

```bash
docker compose ps
```

```bash
docker compose logs -f nginx
```

```bash
journalctl -u caddy -f
```

Check the nginx config, rendered with your domain substituted in:

```bash
docker compose exec nginx nginx -t
```

Recreate from nothing. Containers are disposable, the images come back from GHCR, and
`backend/api/pb_data` is untouched:

```bash
docker compose down && docker compose up -d
```

More symptoms and fixes in [docs/deploying/first-setup.md](docs/deploying/first-setup.md#when-something-is-wrong).
