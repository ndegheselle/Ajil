# Deploying on a fresh server

From an empty VPS to `https://app.lubriciel.ovh`, `https://admin.lubriciel.ovh` and
`https://api.lubriciel.ovh`. Written for
Debian 12 or Ubuntu 22.04/24.04; every command runs on the server unless it says otherwise.

Budget about 30 minutes, most of it waiting on DNS and the certificates.

- [What you are building](#what-you-are-building)
- [0. What you need first](#0-what-you-need-first)
- [1. Point the domain at the server](#1-point-the-domain-at-the-server)
- [2. Create a user and lock down SSH](#2-create-a-user-and-lock-down-ssh)
- [3. Firewall](#3-firewall)
- [4. Install Docker](#4-install-docker)
- [5. Get the code and configure it](#5-get-the-code-and-configure-it)
- [6. Start the stack](#6-start-the-stack)
- [7. Install Caddy, for HTTPS](#7-install-caddy-for-https)
- [8. Set up PocketBase](#8-set-up-pocketbase)
- [9. Check it works](#9-check-it-works)
- [10. Automatic deploys](#10-automatic-deploys)
  - [Back up](#back-up)
  - [Restore a backup](#restore-a-backup)
- [11. Another environment on the same server](#11-another-environment-on-the-same-server)
- [When something is wrong](#when-something-is-wrong)

## What you are building

Caddy on the host, and behind it one stack of four containers per environment, each defined by
[compose.yml](../../backend/compose.yml) in its own checkout:

```
                            :80  :443
                              |
                 +------------v------------+
                 |    Caddy, on the host   |   TLS and certificates, for every environment
                 +------------+------------+
                              |  127.0.0.1:8080        (another environment: :8081, ...)
                 +------------v------------+
                 |          nginx          |   routing by hostname
                 +---+--------+--------+---+   (lubriciel.ovh redirects to app.)
     app.lubriciel.ovh        |        api.lubriciel.ovh
                 |   admin.lubriciel.ovh   |
            +----v---+   +----v---+   +----v---+
            |  app   |   | admin  |   |  api   |
            |Flutter |   |  Vue   |   |PocketB.|
            +--------+   +--------+   +---+----+
                                          |
                                    api/pb_data     the only state on the host
```

Only Caddy listens on the internet. Each stack's `nginx` publishes one port, on `127.0.0.1`,
and `app`, `admin` and `api` have no route from outside except through it, so PocketBase is
never exposed directly.

Two things in a checkout hold everything specific to its environment:

| Path | Holds | In git? |
|---|---|---|
| `.env` | the environment's name, its port and its domains | no — you create it |
| `api/pb_data/` | database, uploaded files, PocketBase settings | no — created on first run |

The certificates are Caddy's, in `/var/lib/caddy`. Caddy gets them again by itself if they are
lost, so they need no backup.

Everything else is rebuilt from the repository, so a rebuild can never lose data and these
two are all you have to back up.

## 0. What you need first

- A VPS with a public IPv4 address, root or sudo access, and at least 1 GB of RAM. It
  never builds anything: it pulls the images CI built.
- The `lubriciel.ovh` domain, with access to its DNS zone.
- An SSH key on your own machine. If you do not have one:

  ```bash
  ssh-keygen -t ed25519 -C "lubriciel"
  ```

## 1. Point the domain at the server

Do this first — DNS takes time to propagate, and Let's Encrypt will refuse to issue a
certificate until it resolves. In the OVH control panel, under *Domains > lubriciel.ovh >
DNS zone*, create four A records pointing at the server's IP:

| Type | Sub-domain | Target |
|---|---|---|
| A | *(empty)* | `<server-ip>` |
| A | `app` | `<server-ip>` |
| A | `admin` | `<server-ip>` |
| A | `api` | `<server-ip>` |

Check from your own machine, not from the server, and wait until all four answer with the
server's IP:

```bash
dig +short lubriciel.ovh
```

```bash
dig +short app.lubriciel.ovh
```

```bash
dig +short admin.lubriciel.ovh
```

```bash
dig +short api.lubriciel.ovh
```

## 2. Create a user and lock down SSH

Log in as root, then create a user for yourself — the deploy does not need root beyond
installing Docker:

```bash
adduser lestrade
```

```bash
usermod -aG sudo lestrade
```

Copy your SSH key over, still as root:

```bash
mkdir -p /home/lestrade/.ssh && cp ~/.ssh/authorized_keys /home/lestrade/.ssh/ && chown -R lestrade:lestrade /home/lestrade/.ssh && chmod 700 /home/lestrade/.ssh && chmod 600 /home/lestrade/.ssh/authorized_keys
```

Open a **second** terminal and confirm `ssh lestrade@<server-ip>` works before going on — if
it does not, you still have the root session to fix it with.

Once it works, turn off password logins. In `/etc/ssh/sshd_config` set:

```
PasswordAuthentication no
PermitRootLogin no
```

```bash
sudo systemctl restart ssh
```

## 3. Firewall

Only SSH and the two web ports need to be reachable. Caddy listens on 80 and 443; Docker
publishes each stack's port on `127.0.0.1` only, and everything else stays on the internal
networks.

```bash
sudo apt update && sudo apt install -y ufw
```

```bash
sudo ufw allow OpenSSH && sudo ufw allow 80/tcp && sudo ufw allow 443/tcp && sudo ufw enable
```

> Docker writes its own iptables rules and bypasses ufw for published ports. That is
> harmless here, because a port published on `127.0.0.1` is not reachable from outside anyway.

## 4. Install Docker

From Docker's own repository — the distribution packages are too old for the Compose plugin:

```bash
sudo apt update && sudo apt install -y ca-certificates curl git
```

```bash
sudo install -m 0755 -d /etc/apt/keyrings && sudo curl -fsSL https://download.docker.com/linux/$(. /etc/os-release && echo "$ID")/gpg -o /etc/apt/keyrings/docker.asc && sudo chmod a+r /etc/apt/keyrings/docker.asc
```

```bash
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/$(. /etc/os-release && echo "$ID") $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
```

```bash
sudo apt update && sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
```

Let your user run Docker without sudo. The group only applies to new sessions, so log out
and back in afterwards:

```bash
sudo usermod -aG docker $USER
```

```bash
docker run --rm hello-world
```

## 5. Get the code and configure it

```bash
git clone https://github.com/ndegheselle/Aventurette-web.git ~/Aventurette-web && cd ~/Aventurette-web/backend
```

There is no `npm install`, `flutter build` or even `docker build` here. The images are built
by CI and pulled from GHCR, so the server never needs Node, Flutter or Go.

**Access to the images.** They are private, like the repository, and the server reads them with a
token of its own. On GitHub, under *Settings > Developer settings > Personal access tokens >
Tokens (classic)*, create one with the `read:packages` scope only. Fine-grained tokens cannot read
packages. Then, as the user that will run the stack and the deploys:

```bash
docker login ghcr.io -u ndegheselle
```

Paste the token as the password. Docker keeps it in `~/.docker/config.json`, and every
environment on the server uses it. When it expires, deploys fail at the pull: create a new one
and log in again.

Now the one file to edit:

```bash
cp .env.example .env && nano .env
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

`ENVIRONMENT` names the GitHub environment and, for staging, the branch it deploys from,
`COMPOSE_PROJECT_NAME` the name of its stack, and
`HTTP_PORT` where its nginx listens, on `127.0.0.1`. All three must be unique on the server.

That is the only place in the stack where the domains are written. From there they reach the
nginx vhosts (substituted into `nginx/templates/` on container start) and the API URL both
apps read when their containers start. The one other place is Caddy's config, in [step 7](#7-install-caddy-for-https).

## 6. Start the stack

The server only runs images CI has built, so build some first. On GitHub, under *Actions >
deploy > Run workflow*, run it on `main`. A manual run checks the code, builds the four images
and pushes them to GHCR, and deploys nothing. Once it is green, on the server:

```bash
sh scripts/deploy.sh origin/main
```

The same script as every deploy: it checks out `main`'s head, pulls its images, backs up the
still empty `api/pb_data` and starts the stack. If `main` moved since the run, the pull fails:
run the workflow again. When it finishes:

```bash
docker compose ps
```

All four containers should be `Up`, with `api` reaching `healthy` within a minute. The stack
answers on `127.0.0.1` only, by hostname:

```bash
curl -s -H 'Host: api.lubriciel.ovh' http://127.0.0.1:8080/api/health
```

## 7. Install Caddy, for HTTPS

From Caddy's own repository:

```bash
sudo apt install -y debian-keyring debian-archive-keyring apt-transport-https curl
```

```bash
curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/gpg.key' | sudo gpg --dearmor -o /usr/share/keyrings/caddy-stable-archive-keyring.gpg
```

```bash
curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/debian.deb.txt' | sudo tee /etc/apt/sources.list.d/caddy-stable.list
```

```bash
sudo apt update && sudo apt install -y caddy
```

Then its config. [edge/Caddyfile.example](../../backend/edge/Caddyfile.example) holds one block
per environment: the environment's four hostnames, and the `HTTP_PORT` of its `.env`. Keep the
production block, delete the staging one until [step 11](#11-another-environment-on-the-same-server),
and set the email Let's Encrypt writes to if a renewal fails:

```bash
sudo cp edge/Caddyfile.example /etc/caddy/Caddyfile && sudo nano /etc/caddy/Caddyfile
```

Confirm DNS resolves before reloading — Let's Encrypt rate-limits failed attempts:

```bash
sudo systemctl reload caddy
```

Caddy asks for the certificates on its own, then renews them and redirects HTTP to HTTPS
without anyone touching the server. Follow it:

```bash
journalctl -u caddy -f
```

`certificate obtained successfully` should appear once per hostname.

## 8. Set up PocketBase

Create the first superuser:

```bash
docker compose exec api ./pocketbase superuser create admin@lubriciel.ovh 'a-long-password'
```

Open `https://api.lubriciel.ovh/_/` and log in with it.

**Configure *Settings > Application*.**

| Field | Value |
|---|---|
| Application name | `Aventurette` |
| Application URL | `https://api.lubriciel.ovh` |

The name is `{APP_NAME}` in the email templates, so it is what users see in the subject and
signature of their sign-in code. The URL is `{APP_URL}`, and the templates' links point to
`{APP_URL}/_/…`, the PocketBase pages served on the API host. That is why it is the API
domain and not the site's. Leave either one at its default and the emails say `Acme` and link
to `http://localhost:8090`.

Then set the user IP proxy header to `X-Forwarded-For`. PocketBase is behind a reverse proxy, so
without this every request looks like it comes from the nginx container and rate limiting
and logging are useless — see
[the PocketBase docs](https://pocketbase.io/docs/going-to-production/#using-reverse-proxy).

On the same page, enable the *Batch API*. It is off by default, and the back office saves an entity
together with its children in a single batch request
([packages/pocketbase/src/batch.ts](../../frontend/packages/pocketbase/src/batch.ts)). Without it,
every such save fails with a `403`. Raise *Max allowed batch requests* if a save sends more
records than the limit allows.

While you are there, turn on *Settings > Backups* on a schedule.

**Configure *Settings > Mail settings*.** Users sign in with a one-time code sent by email, so
without an SMTP server nobody can log in. Take the server details from your mail provider:

| Field | Value |
|---|---|
| Sender name | `Aventurette` |
| Sender address | an address on the domain, such as `no-reply@lubriciel.ovh` |
| Use SMTP mail server | on |
| SMTP server host | your provider's SMTP host |
| Port | `465`, or `587` |
| Username / Password | the mailbox's credentials |
| TLS encryption | *Always* on port 465, *Auto (StartTLS)* on 587 |

The sender address must be one the SMTP account is allowed to send as. Otherwise the provider
refuses the message, or it lands in spam because the domain's SPF and DKIM records do not cover
it. Save, then use *Send test email* on the same page and check that it reaches your inbox.

Port 25 is blocked by most VPS providers, so do not use it. The api container needs no extra
firewall rule: ufw only filters incoming traffic, and the SMTP connection is outgoing.

**Accounts.** Anyone signs up from the app. Only an account whose email is verified signs in:
the first code sent to it verifies it. To create one yourself, use *Collections > users > New
record* with their email and any password (they never use it — the login screen asks for a
code), and tick `verified` unless their first code should do it. Leave `role` empty for a plain
user. Removing the record removes their access.

You do not have to create collections. The schema is committed as migration files under
`api/migrations/` and was applied automatically when the container started. Automigrate is
off in a compiled binary, so the running server never writes schema of its own — schema
changes are made in development and deployed as code.

## 9. Check it works

```bash
curl -I https://app.lubriciel.ovh
```

```bash
curl -I https://admin.lubriciel.ovh
```

```bash
curl -I https://lubriciel.ovh
```

```bash
curl -s https://api.lubriciel.ovh/api/health
```

```bash
curl -I http://admin.lubriciel.ovh
```

The bare domain should answer with a `301` to `https://app.lubriciel.ovh`, and the last one with
a `308` from Caddy to `https://`. Then open `https://app.lubriciel.ovh` and `https://admin.lubriciel.ovh` in a
browser, sign in, and confirm the requests go to `api.lubriciel.ovh` in the network tab.

## 10. Automatic deploys

From here on, pushing a version tag, `v1.4.0` say, deploys production.
[.github/workflows/deploy.yml](../../.github/workflows/deploy.yml) runs the same check as every
other push. If it passes, it builds the images and pushes them to GHCR, then connects to the
server over SSH and runs [scripts/deploy.sh](../../backend/scripts/deploy.sh) with the tag's
commit, which does four things:

1. checks out that commit;
2. pulls that commit's images from GHCR while the current version keeps serving. The workflow
   built and pushed them just before;
3. backs up `api/pb_data` with [scripts/backup.sh](../../backend/scripts/backup.sh);
4. restarts on the new images. Migrations run as the api starts.

If any step fails, the script stops and the running version stays up.

Set it up once.

**A key just for GitHub.** On the server, as your user:

```bash
ssh-keygen -t ed25519 -N '' -C github-deploy -f ~/.ssh/github-deploy
```

Allow it in `~/.ssh/authorized_keys`, pinned to the deploy script. Whatever the client asks
for, this key can only run `deploy.sh`:

```bash
echo "command=\"sh $HOME/Aventurette-web/backend/scripts/deploy.sh\",no-port-forwarding,no-agent-forwarding,no-X11-forwarding,no-pty $(cat ~/.ssh/github-deploy.pub)" >> ~/.ssh/authorized_keys
```

**The secrets.** On GitHub, under *Settings > Environments*, create an environment named
`production`, and add these four secrets to it:

| Secret | Value |
|---|---|
| `DEPLOY_KEY` | the private key: `cat ~/.ssh/github-deploy` |
| `DEPLOY_HOST` | the server's IP |
| `DEPLOY_USER` | `lestrade` |
| `DEPLOY_KNOWN_HOSTS` | the output of `ssh-keyscan <server-ip>`, run from your own machine |

Then delete the private key from the server. GitHub has its own copy now:

```bash
rm ~/.ssh/github-deploy
```

**Only tags deploy production.** Still in the `production` environment, under *Deployment
branches and tags*, choose *Selected branches and tags* and add the tag rule `v*`. GitHub then
refuses any run of the workflow that is not a version tag, whatever the workflow says. Then,
under *Settings > Rules > Rulesets*, add a tag ruleset on `v*` that restricts creations, updates
and deletions, with yourself in the bypass list: only you can release.

**The first release.** From your own machine:

```bash
git tag v1.0.0 && git push origin v1.0.0
```

That push is also the first automatic deploy. Follow it under the *Actions* tab. The server's
checkout is left on the deployed commit, detached from any branch.

### Back up

`api/pb_data` is the entire application state, and every deploy archives it first into
`backups/pb_data-<date>.tar.gz`. The last 10 archives are kept. To take one outside a deploy:

```bash
sh scripts/backup.sh
```

The script stops the api for the few seconds the archive takes. A copy taken while
PocketBase is running would not be consistent, because SQLite may still have writes in its
WAL. The scheduled snapshots from the admin UI (*Settings > Backups*, see
[step 8](#8-set-up-pocketbase)) are separate and land in `api/pb_data/backups`.

Both folders live in the checkout on the server, so copy them off from time to time, from your own machine:

```bash
scp -r nicolas@<server-ip>:Aventurette-web/backend/backups .
```

### Restore a backup

To undo a deploy whose migration went wrong, deploy the last good tag again
([deploying.md](deploying.md)).
That brings back the old code, but the database keeps the new schema. Then restore the
archive taken before the bad deploy. That is the second-newest one, because the rollback
deploy took a backup too. From `backend/`:

```bash
docker compose stop api
```

```bash
docker compose run --rm --no-deps -v "$PWD/backups:/backups" --entrypoint sh api -c 'find /app/pb_data -mindepth 1 -maxdepth 1 ! -name backups -exec rm -rf {} + && tar xzf /backups/pb_data-<date>.tar.gz -C /app'
```

```bash
docker compose start api
```

This replaces everything in `pb_data` except PocketBase's own `backups/` folder. That folder
is not in the archive, so it is kept as it is.

Restart one service, or stop and start the lot:

```bash
docker compose restart nginx
```

```bash
docker compose down
```

```bash
docker compose up -d
```

## 11. Another environment on the same server

A staging copy, say, on `*.staging.lubriciel.ovh`. It is a second checkout with its own `.env`
and its own `pb_data`, deployed from its own branch, behind the same Caddy.

**DNS.** Four more A records, as in [step 1](#1-point-the-domain-at-the-server): `staging`,
`app.staging`, `admin.staging` and `api.staging`.

**The checkout.**

```bash
git clone https://github.com/ndegheselle/Aventurette-web.git ~/Aventurette-staging && cd ~/Aventurette-staging/backend
```

```bash
cp .env.example .env && nano .env
```

```
ENVIRONMENT=staging
COMPOSE_PROJECT_NAME=aventurette-${ENVIRONMENT}
HTTP_PORT=8081
DOMAIN=staging.lubriciel.ovh
APP_DOMAIN=app.staging.lubriciel.ovh
ADMIN_DOMAIN=admin.staging.lubriciel.ovh
API_DOMAIN=api.staging.lubriciel.ovh
```

`ENVIRONMENT` and `HTTP_PORT` must differ from every other environment's: two stacks with the
same name replace each other's containers, and two with the same port cannot both start. Leave
`COMPOSE_PROJECT_NAME` as it is: it follows `ENVIRONMENT`.

Start it as the first one, with images of the `staging` branch: run the workflow by hand on
`staging` (*Actions > deploy > Run workflow*), then, with no argument, `deploy.sh` deploys the
head of the branch named like the environment:

```bash
sh scripts/deploy.sh
```

**Caddy.** Add the environment's block to `/etc/caddy/Caddyfile`, pointing at its `HTTP_PORT`,
as in the example's staging block, then:

```bash
sudo systemctl reload caddy
```

**PocketBase.** Its own superuser and settings, as in [step 8](#8-set-up-pocketbase), on
`https://api.staging.lubriciel.ovh/_/`.

**Automatic deploys.** [deploy.yml](../../.github/workflows/deploy.yml) deploys on a push to a
branch listed under `on.push.branches`, `staging` included; add the environment's name there if
it is another one. Production alone deploys from tags. Then, as in [step 10](#10-automatic-deploys), with this checkout's path:

```bash
ssh-keygen -t ed25519 -N '' -C github-deploy-staging -f ~/.ssh/github-deploy-staging
```

```bash
echo "command=\"sh $HOME/Aventurette-staging/backend/scripts/deploy.sh\",no-port-forwarding,no-agent-forwarding,no-X11-forwarding,no-pty $(cat ~/.ssh/github-deploy-staging.pub)" >> ~/.ssh/authorized_keys
```

On GitHub, create an environment named `staging` with the same four secrets: this new key as
`DEPLOY_KEY`, and the same host, user and known hosts. Its deployment rule is the branch `staging`. Delete the private key from the server,
then push the branch from your own machine:

```bash
git push origin main:staging
```

**Memory.** Two environments mean two stacks running side by side, but nothing is ever built
on the server, so 1 GB holds both. The GHCR login of
[step 5](#5-get-the-code-and-configure-it) already covers this environment.

## When something is wrong

Start here — which containers are up, and what did they say:

```bash
docker compose ps
```

```bash
docker compose logs -f nginx
```

**A deploy failed.** The workflow log under *Actions* shows the output of `deploy.sh`, and
the `==>` lines show which step stopped it. The running version is still the previous one. If
the backup failed, the api was started again anyway. If it is `Permission denied (publickey)`,
check the `authorized_keys` line and the `DEPLOY_*` secrets from
[step 10](#10-automatic-deploys).

**A hostname answers with an error from Caddy, or no certificate.** Ask Caddy, then the stack
behind it:

```bash
journalctl -u caddy -n 50
```

```bash
curl -I -H 'Host: app.lubriciel.ovh' http://127.0.0.1:8080
```

A `502` from Caddy means the stack is not answering on the port its block names: compare it
with `HTTP_PORT` in the `.env`, and check `docker compose ps`. A certificate that is never
obtained is DNS, the firewall, or something else already holding port 80
(`sudo ss -tlnp | grep :80`). Let's Encrypt allows 5 failures per hostname per hour, and Caddy
spaces its retries out on its own.

**nginx keeps restarting.** Almost always a config error. Ask it:

```bash
docker compose exec nginx nginx -t
```

If it will not stay up long enough for that, look at the rendered vhosts — the templates
with your domain substituted in:

```bash
docker compose run --rm --entrypoint sh nginx -c 'cat /etc/nginx/conf.d/*.conf'
```

**An app loads but every API call fails.** Check which host the browser is calling: it is in
`/config.js` on both apps' domains, written from `API_DOMAIN` when their containers start. Fix
`.env`, then `docker compose up -d app admin`.

**A deploy fails at the pull.** Either the commit was never built (run the workflow by hand
on it), or the GHCR token expired: log in again as in
[step 5](#5-get-the-code-and-configure-it).

**Reset the containers without touching data.** Containers are disposable and the images come
back from GHCR; `api/pb_data` is not, and nothing below touches it:

```bash
docker compose down && docker compose up -d
```