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

Live at [app.weareajil.com](https://app.weareajil.com) (the clients' app, built for the web) and
[admin.weareajil.com](https://admin.weareajil.com) (the back office), with the API on
[api.weareajil.com](https://api.weareajil.com). The bare [weareajil.com](https://weareajil.com)
redirects to the clients' app, and every `weareajil.fr` and `lubriciel.ovh` name, the old domain,
to the same name on `weareajil.com`.

# First setup

## Setup

Get the app with its submodule: `standards/` holds the shared
[dev standards](https://github.com/ndegheselle/dev-standards) that `CLAUDE.md` imports.
(The `chapelure` library used to be a submodule too; it is now a workspace package.)

```bash
git clone --recurse-submodules https://github.com/ndegheselle/Ajil.git
# already cloned without it:
git submodule update --init
```

To move to the latest standards, run `git submodule update --remote standards` and commit
the new pointer.

Install once from `frontend/` — the workspace owns the lockfile, so do not run
`npm install` inside `frontend/admin/`:

```bash
cd Ajil/frontend && npm install
```

Create the dev server's env file. This one points at a local PocketBase; the deployed domains
live in `backend/kamal/` instead (see below):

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
summary; the day-to-day commands are in [docs/deploying/deploying.md](docs/deploying/deploying.md).

## The stack

[Kamal](https://kamal-deploy.org) deploys each image as a service of its own, behind
kamal-proxy, which holds ports 80 and 443, gets the certificates and routes by hostname for every
environment on the server ([ADR 0031](docs/adr/0031-kamal-deploys-each-service-behind-kamal-proxy.md)).
The server only needs Docker: it holds no copy of the code, only each environment's data, in
`/var/lib/ajil/<environment>/`.

| Service | Built from | Kamal config | Served on |
|---|---|---|---|
| `ajil-app` | `frontend/mobile/Dockerfile` | `backend/kamal/app.yml` | the app domain |
| `ajil-admin` | `frontend/admin/Dockerfile` | `backend/kamal/admin.yml` | the admin domain |
| `ajil-api` | `backend/api/Dockerfile` | `backend/kamal/api.yml` | the API domain; PocketBase, with `pb_data` mounted from the host |
| `ajil-redirect` | `backend/redirect/Dockerfile` | `backend/kamal/redirect.yml` | every hostname that only redirects: the bare domain to the app domain, another domain to the canonical one |

The manager app of [ADR 0025](docs/adr/0025-structures-are-managed-in-a-web-app.md) is not part of
the stack yet.

## Configuration

Each environment is a Kamal destination. Its hostnames are in one file per service,
`backend/kamal/<service>.<environment>.yml`; what the services share, the server and the
registry, is in `backend/kamal/shared.yml`. The API's hostname is also the `API_URL` that the back
office and the clients' app read from `/config.js`, which each of their containers writes when it
starts, with the version deployed and its commit, which every service shows
([ADR 0039](docs/adr/0039-each-service-shows-the-version-it-runs.md)). The images name no
environment, so the same image runs on every one.

The server's address and the user Kamal connects as are not in git: the deploy reads them from
`DEPLOY_HOST` and `DEPLOY_USER`, which the workflow takes from the GitHub environment's secrets.

> `frontend/admin/.env` is a different file, for the local dev server only. It is kept out of the
> Docker build context so a localhost value can never end up in a production bundle.

## Deploy an update

Every deploy is a version tag, in staging as in production. Pushing the tag builds the images and
pushes them to GHCR; a run of the deploy workflow from the tag deploys the services you tick with
Kamal ([ADR 0032](docs/adr/0032-images-are-built-by-ci-and-pulled-from-ghcr.md),
[ADR 0033](docs/adr/0033-deploys-are-run-by-hand-from-a-version-tag.md)). One form tags the
version on `main` and deploys it: *Actions > release > Run workflow*
([ADR 0042](docs/adr/0042-a-release-tags-and-deploys-from-one-form.md)), or

```bash
gh workflow run release.yml -f version=v1.4.0 -f environment=staging
```

Choosing the services, promoting, rolling back, tagging by hand and deploying by hand are in
[docs/deploying/deploying.md](docs/deploying/deploying.md).
The one thing that holds state, `pb_data`, is a host directory, backed up before every deploy, so
no new image can lose it.

## Try the images locally

`backend/compose.yml` builds the three images that serve something and runs them on this machine, each on its own
port: the back office on http://localhost:8080, the clients' app on http://localhost:8081 and
PocketBase on http://localhost:8090. From `backend/`:

```bash
docker compose up -d --build
```

# Debug

From `backend/`, with Kamal set up as in
[docs/deploying/deploying.md](docs/deploying/deploying.md#kamal-on-your-own-machine), see what is
running, and what it said:

```bash
kamal details -c kamal/api.yml -d production
```

```bash
kamal app logs -c kamal/api.yml -d production
```

```bash
kamal proxy logs -c kamal/api.yml -d production
```

More symptoms and fixes in [docs/deploying/first-setup.md](docs/deploying/first-setup.md#when-something-is-wrong).
