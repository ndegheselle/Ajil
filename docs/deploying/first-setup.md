# Deploying on a fresh server

From an empty VPS to `https://app.weareajil.com`, `https://admin.weareajil.com` and
`https://api.weareajil.com`. Written for
Debian 12 or Ubuntu 22.04/24.04. Steps 1 to 4 run on the server; from step 5 on, nothing does:
GitHub deploys with [Kamal](https://kamal-deploy.org) over SSH, and so do you, from your own
machine, when you need to.

Budget about 30 minutes, most of it waiting on DNS and the first build.

- [What you are building](#what-you-are-building)
- [0. What you need first](#0-what-you-need-first)
- [1. Point the domain at the server](#1-point-the-domain-at-the-server)
- [2. Create a user and lock down SSH](#2-create-a-user-and-lock-down-ssh)
- [3. Firewall](#3-firewall)
- [4. Install Docker](#4-install-docker)
- [5. Let GitHub deploy](#5-let-github-deploy)
- [6. The first deploy](#6-the-first-deploy)
- [7. Set up PocketBase](#7-set-up-pocketbase)
- [8. Check it works](#8-check-it-works)
- [9. Back up and restore](#9-back-up-and-restore)
- [10. Another environment on the same server](#10-another-environment-on-the-same-server)
- [Moving a server from Caddy to Kamal](#moving-a-server-from-caddy-to-kamal)
- [When something is wrong](#when-something-is-wrong)

## What you are building

kamal-proxy holds ports 80 and 443 for every environment, and behind it each environment runs
four containers, each a Kamal service configured in [backend/kamal/](../../backend/kamal)
([ADR 0031](../adr/0031-kamal-deploys-each-service-behind-kamal-proxy.md)):

```
                            :80  :443
                              |
                 +------------v-------------------+
                 |          kamal-proxy           |   TLS, certificates and routing by
                 +---+--------+--------+--------+-+   hostname, for every environment
                     |        |        |        |
                app. |  admin.|    api.| weareajil.com, weareajil.fr,
                     |        |        |        | lubriciel.ovh
                +----v---+ +--v-----+ +v-------+ +v--------+
                |  app   | | admin  | |  api   | | redirect|   ajil-<service>-production
                |Flutter | |  Vue   | |PocketB.| |  nginx  |
                +--------+ +--------+ +---+----+ +---------+
                                          |
                     /var/lib/ajil/production/pb_data     the only state on the server
```

Only kamal-proxy listens on the internet. No container publishes a port, so PocketBase is never
exposed directly. `redirect` serves every hostname that only redirects: the bare domains to
`app.weareajil.com`, and every `weareajil.fr` and `lubriciel.ovh` name to the same name on
`weareajil.com`. `lubriciel.ovh` is the domain production used to live on.

Everything about an environment is in git, in `backend/kamal/<service>.<environment>.yml`,
except two things:

| What | Where | Backed up? |
|---|---|---|
| the server's address and the user Kamal connects as | the GitHub environment's secrets, `DEPLOY_HOST` and `DEPLOY_USER` | — |
| database, uploaded files, PocketBase settings | `/var/lib/ajil/<environment>/pb_data` on the server | yes, see [step 9](#9-back-up-and-restore) |

The certificates are kamal-proxy's, in its own Docker volume. It gets them again by itself if
they are lost, so they need no backup.

## 0. What you need first

- A VPS with a public IPv4 address, root or sudo access, and at least 1 GB of RAM. It
  never builds anything: it pulls the images CI built.
- The `weareajil.com` and `weareajil.fr` domains, and `lubriciel.ovh` while its old links
  should keep working, with access to their DNS zones.
- An SSH key on your own machine. If you do not have one:

  ```bash
  ssh-keygen -t ed25519 -C "ajil"
  ```

- For the steps you run by hand, Kamal on your own machine, set up as in
  [deploying.md](deploying.md#kamal-on-your-own-machine). The workflow deploys without it.

## 1. Point the domain at the server

Do this first — DNS takes time to propagate, and Let's Encrypt will refuse to issue a
certificate until it resolves. Each of `weareajil.com`, `weareajil.fr` and `lubriciel.ovh` needs
two A records pointing at the server's IP, one for the bare domain and a wildcard for every name
under it:

| Type | Sub-domain | Target |
|---|---|---|
| A | *(empty)* | `<server-ip>` |
| A | `*` | `<server-ip>` |

The wildcard answers for any name that has no record of its own, at any depth: `app`, `admin`,
`api`, and staging's `app.staging` and the rest ([step 10](#10-another-environment-on-the-same-server)).
So do not add a record for one of those names, `staging` above all: a name that exists stops the
wildcard from answering for the names under it. Any other name resolves to the server too, but
kamal-proxy routes it nowhere and gets no certificate for it.

They are A records, not the registrar's own redirection: the server redirects the `weareajil.fr`
and `lubriciel.ovh` names itself, and needs them pointed at it to get their certificates.

In the OVH control panel, under *Web Cloud > Domain names > <the domain> > DNS zone*, *Change in
text format* takes the two records as zone-file lines:

```
@    3600 IN A <server-ip>
*    3600 IN A <server-ip>
```

That editor replaces the whole zone. Keep its `NS`, `MX` and `TXT` lines, or the domain's mail
stops, and remove OVH's defaults: the bare domain's `A` and `AAAA` records to OVH's parking
page, and the `www` record. An `AAAA` left behind sends IPv6 visitors to the parking page, and
Let's Encrypt too, which then refuses the bare domain's certificate.

Check from your own machine, not from the server, and wait until each answers with the
server's IP, then the same for the other two domains:

```bash
dig +short weareajil.com
```

```bash
dig +short app.weareajil.com
```

```bash
dig +short app.staging.weareajil.com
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

Only SSH and the two web ports need to be reachable. kamal-proxy listens on 80 and 443; the
containers behind it publish no port, and stay on Docker's internal `kamal` network.

```bash
sudo apt update && sudo apt install -y ufw
```

```bash
sudo ufw allow OpenSSH && sudo ufw allow 80/tcp && sudo ufw allow 443/tcp && sudo ufw enable
```

> Docker writes its own iptables rules and bypasses ufw for published ports. That is
> harmless here: the only ports Docker publishes are kamal-proxy's 80 and 443, which are open
> anyway.

## 4. Install Docker

From Docker's own repository — the distribution packages are too old for the Compose plugin:

```bash
sudo apt update && sudo apt install -y ca-certificates curl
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

Let your user run Docker without sudo: Kamal connects as this user and runs `docker` commands.
The group only applies to new sessions, so log out and back in afterwards:

```bash
sudo usermod -aG docker $USER
```

```bash
docker run --rm hello-world
```

Docker is all the server needs. Kamal brings everything else as containers, and never needs a
copy of the code on the server.

## 5. Let GitHub deploy

From here on, every deploy is a version tag, `v1.4.0` say
([ADR 0033](../adr/0033-deploys-are-run-by-hand-from-a-version-tag.md)). Pushing it runs
[.github/workflows/deploy.yml](../../.github/workflows/deploy.yml), which runs the same check as
every other push. If it passes, it builds the images and pushes them to GHCR, and stops there.
Run by hand from the tag, the workflow deploys the services ticked: it runs
[scripts/deploy.sh](../../backend/scripts/deploy.sh), which deploys them with Kamal over SSH:

1. pulls the version's images on the server, while the current version keeps serving;
2. makes sure kamal-proxy is running, and starts it the first time;
3. when the api is ticked, stops it and backs up `pb_data`, except on the first deploy;
4. starts the new api, and waits for it to answer. Migrations run as it starts. If it does not
   come up, the previous api is started again and the deploy stops there;
5. deploys the back office and the clients' app, if ticked, then the redirects, without
   downtime.

The api is down from step 3 to step 4, a few seconds: two PocketBase must never share one
database.

Set it up once.

**A key just for GitHub.** On your own machine, not on the server:

```bash
ssh-keygen -t ed25519 -N '' -C github-deploy -f github-deploy
```

Let it in on the server, as your user. From your own machine:

```bash
ssh-copy-id -i github-deploy.pub lestrade@<server-ip>
```

The key can do anything this user can, and a user in the `docker` group is as good as root.
Kamal runs `docker` commands over SSH, so the key cannot be pinned to a single script. Only
GitHub keeps the private key.

**The secrets.** On GitHub, under *Settings > Environments*, create an environment named
`production`, and add these four secrets to it:

| Secret | Value |
|---|---|
| `DEPLOY_KEY` | the private key: the content of `github-deploy` |
| `DEPLOY_HOST` | the server's IP |
| `DEPLOY_USER` | `lestrade` |
| `DEPLOY_KNOWN_HOSTS` | the output of `ssh-keyscan <server-ip>`, run from your own machine |

Then delete the key pair from your machine. GitHub has its own copy now:

```bash
rm github-deploy github-deploy.pub
```

There is no registry token to set up. Kamal logs the server in to GHCR at each deploy, with the
deploy job's own token, which only lives as long as the job.

**Only tags deploy.** Still in the `production` environment, under *Deployment
branches and tags*, choose *Selected branches and tags* and add the tag rule `v*`. GitHub then
refuses any run of the workflow that is not a version tag, whatever the workflow says. Then,
under *Settings > Rules > Rulesets*, add a tag ruleset on `v*` that restricts creations, updates
and deletions, with yourself in the bypass list: only you can create a version tag.

**A token for the release.** The release workflow tags the version and starts the deploy for you
([ADR 0042](../adr/0042-a-release-tags-and-deploys-from-one-form.md)), so it needs a token of
yours: the ruleset above refuses the workflow's own. On GitHub, under *Settings > Developer
settings > Personal access tokens > Fine-grained tokens*, generate one for this repository only,
with these permissions, all *Read and write*:

- *Contents*, to create the tag;
- *Actions*, to start the deploy;
- *Workflows*, since the tagged commit holds the workflows: GitHub may refuse a token without
  it a ref to such a commit.

Save it in the repository's secrets, not an environment's: *Settings > Secrets and variables >
Actions > New repository secret*, named `RELEASE_TOKEN`. Note when it expires: a release fails
at its tag step once it has. Anyone who may run workflows here can then release with
it.

## 6. The first deploy

Confirm that DNS resolves first ([step 1](#1-point-the-domain-at-the-server)): kamal-proxy asks
Let's Encrypt for the certificates as soon as the services are deployed, and Let's Encrypt
rate-limits failed attempts. Then, from your own machine, tag the version and, once its images
are built, deploy it:

```bash
git tag v1.0.0 && git push origin v1.0.0
```

```bash
gh workflow run deploy.yml --ref v1.0.0 -f environment=production
```

Follow it under the *Actions* tab. The first deploy also starts kamal-proxy, creates
`/var/lib/ajil/production/`. It takes no backup: there is nothing to back up yet. kamal-proxy gets a
certificate for each hostname on the first request to it, so the first page load takes a
second or two longer.

## 7. Set up PocketBase

Create the first superuser, from `backend/` on your own machine, with Kamal set up as in
[deploying.md](deploying.md#kamal-on-your-own-machine). `--reuse` runs it in the api container
that is running:

```bash
kamal app exec -c kamal/api.yml -d production --reuse "./pocketbase superuser create admin@weareajil.com 'a-long-password'"
```

Open `https://api.weareajil.com/_/` and log in with it.

**Configure *Settings > Application*.**

| Field | Value |
|---|---|
| Application name | `Aventurette` |
| Application URL | `https://api.weareajil.com` |

The name is `{APP_NAME}` in the email templates, so it is what users see in the subject and
signature of their sign-in code. The URL is `{APP_URL}`, and the templates' links point to
`{APP_URL}/_/…`, the PocketBase pages served on the API host. That is why it is the API
domain and not the site's. Leave either one at its default and the emails say `Acme` and link
to `http://localhost:8090`.

Then set the user IP proxy header to `X-Forwarded-For`. PocketBase is behind a reverse proxy, so
without this every request looks like it comes from kamal-proxy, and rate limiting and logging
are useless. kamal-proxy sets the header to the visitor's address, and to nothing else — see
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
| Sender address | an address on the domain, such as `no-reply@weareajil.com` |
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
`backend/api/migrations/` and was applied automatically when the container started. Automigrate is
off in a compiled binary, so the running server never writes schema of its own — schema
changes are made in development and deployed as code.

## 8. Check it works

```bash
curl -I https://app.weareajil.com
```

```bash
curl -I https://admin.weareajil.com
```

```bash
curl -I https://weareajil.com
```

```bash
curl -s https://api.weareajil.com/api/health
```

```bash
curl -I http://admin.weareajil.com
```

```bash
curl -I https://admin.lubriciel.ovh
```

The bare domain should answer with a `308` to `https://app.weareajil.com`, the `http://` one
with a `301` from kamal-proxy to `https://`, and the last one with a `308` to
`https://admin.weareajil.com`, as every `weareajil.fr` and `lubriciel.ovh` name does. Then open
`https://app.weareajil.com` and `https://admin.weareajil.com` in a browser, sign in, and confirm
the requests go to `api.weareajil.com` in the network tab.

## 9. Back up and restore

### Back up

`/var/lib/ajil/production/pb_data` is the entire application state. Every deploy archives it
first into `/var/lib/ajil/production/backups/pb_data-<date>.tar.gz`, and the last 10 archives are
kept. To take one outside a deploy, from `backend/` on your own machine, note the running
version, then stop the api, archive and start it again:

```bash
kamal app version -c kamal/api.yml -d production
```

```bash
kamal app stop -c kamal/api.yml -d production
```

```bash
kamal app exec -c kamal/api.yml -d production 'sh /app/backup.sh'
```

```bash
kamal app start -c kamal/api.yml -d production --version <the version noted above>
```

The api is stopped while the archive is written. A copy taken while PocketBase is running would
not be consistent, because SQLite may still have writes in its WAL. The scheduled snapshots from
the admin UI (*Settings > Backups*, see [step 7](#7-set-up-pocketbase)) are separate and land in
`pb_data/backups`.

Both live only on the server, so copy them off from time to time, from your own machine:

```bash
scp -r lestrade@<server-ip>:/var/lib/ajil/production/backups .
```

### Restore a backup

To undo a deploy whose migration went wrong, deploy the last good tag again
([deploying.md](deploying.md#roll-back)). That brings back the old code, but the database keeps
the new schema. Then restore the archive taken before the bad deploy. That is the second-newest
one, because the rollback deploy took a backup too. List them:

```bash
ssh lestrade@<server-ip> ls -t /var/lib/ajil/production/backups
```

Then, from `backend/` on your own machine, as for a backup, with the archive's name:

```bash
kamal app version -c kamal/api.yml -d production
```

```bash
kamal app stop -c kamal/api.yml -d production
```

```bash
kamal app exec -c kamal/api.yml -d production 'sh /app/restore.sh pb_data-<date>.tar.gz'
```

```bash
kamal app start -c kamal/api.yml -d production --version <the version noted above>
```

This replaces everything in `pb_data` except PocketBase's own `backups/` folder. That folder
is not in the archive, so it is kept as it is.

## 10. Another environment on the same server

A staging copy, say, on `*.staging.weareajil.com`. It is a Kamal destination: its own
containers, its own `/var/lib/ajil/staging/`, deployed from the same version tags, behind the
same kamal-proxy. `staging` is already configured; another one is configured the same way.

**DNS.** Nothing to add: the wildcards of [step 1](#1-point-the-domain-at-the-server) already
answer for `staging`, `app.staging`, `admin.staging` and `api.staging`, on `weareajil.com` and on
`weareajil.fr`, whose names the redirect service sends to their `.com` ones. `lubriciel.ovh` has
no staging names.

**The config.** One file per service in [backend/kamal/](../../backend/kamal), named after the
environment: `api.staging.yml`, `admin.staging.yml`, `app.staging.yml` and
`redirect.staging.yml`. Each holds the service's hostnames; the redirect's also holds where each
of its hostnames goes. Copy production's four for another environment. The admin and app configs
read the API's hostname from `api.<environment>.yml`, so it is written there only.

**The workflow.** [deploy.yml](../../.github/workflows/deploy.yml) offers the environments
listed under its `environment` input, `staging` included; add the environment's name there if it
is another one.

**GitHub.** Create an environment named `staging` with the same four secrets as
[step 5](#5-let-github-deploy): the same key, host, user and known hosts will do, or a key of
its own. Its deployment rule is the tag rule `v*`, as production's. Then deploy a version to it
from your own machine:

```bash
gh workflow run deploy.yml --ref v1.4.0 -f environment=staging
```

**PocketBase.** Its own superuser and settings, as in [step 7](#7-set-up-pocketbase), on
`https://api.staging.weareajil.com/_/`, with `-d staging` in the commands.

**Memory.** Two environments mean six containers side by side, but nothing is ever built on
the server, so 1 GB holds both.

### Copy production's data to staging

To test on real data, replace staging's with production's, anonymised. From `backend/` on your
own machine, set up as in [deploying.md](deploying.md#kamal-on-your-own-machine):

```bash
sh scripts/production-to-staging.sh
```

Production is not touched and does not stop. The copy is the newest archive in
`/var/lib/ajil/production/backups`, the one the last production deploy took, so it holds the data
as of that deploy. To copy newer data, [take a backup](#back-up) of production first.

[The script](../../backend/scripts/production-to-staging.sh) stops staging's api, backs it up,
restores production's archive in it, scrubs it, and starts it again on the version it ran. Its
migrations that production lacks are applied as it starts. The scrub,
`pocketbase scrub-for-staging` ([scrub.go](../../backend/api/scrub.go)):

- gives every user but the admins the email `<id>@anonymised.invalid` and the name `User <id>`,
  and deletes their avatar. No mail to `.invalid` is ever delivered, so staging cannot write to
  a real user;
- ends every session production issued, and clears the codes in flight, the devices users signed
  in from and the request logs;
- sets *Settings > Application* to `https://api.staging.weareajil.com` and adds ` (staging)` to
  the name, and turns off backups to S3, which would land in production's bucket.

It refuses a copy whose files are stored on S3, which staging would then share; nothing is
changed. Everything else comes along: production's superusers and mail server replace staging's.
Admins keep their email, so they sign in to staging as they do to production. Anyone else who
tests staging keeps theirs with `--keep-email`, once per address:

```bash
sh scripts/production-to-staging.sh --keep-email someone@weareajil.com
```

What users wrote themselves, feedback included, is kept as it is, under the anonymised accounts.

If the restore or the scrub fails, staging is left stopped rather than started on production's
data unscrubbed, and the script prints the two commands that put staging's own data back from the
backup it took first. That backup is also how to undo a copy that worked: restore it as in
[Restore a backup](#restore-a-backup), with `-d staging`.

## Moving a server from Caddy to Kamal

A server set up before Kamal ([ADR 0031](../adr/0031-kamal-deploys-each-service-behind-kamal-proxy.md))
runs Caddy on the host and one compose stack per checkout. Moving it keeps its data. The api is
down from step 3 to the end of the deploy, so build the images first.

1. **The GitHub side.** The deploy key in the server's `~/.ssh/authorized_keys` is pinned to
   `deploy.sh`. Edit its line and remove everything before `ssh-ed25519`, so that Kamal can run
   its commands. `DEPLOY_KEY`, `DEPLOY_HOST`, `DEPLOY_USER` and `DEPLOY_KNOWN_HOSTS` stay as
   they are.

2. **Build the images** of the version you will release, without deploying it: push its tag.

   ```bash
   git tag v1.4.0 <commit> && git push origin v1.4.0
   ```

3. **Stop the old stack** on the server, from the old checkout's `backend/`, after a last backup:

   ```bash
   sh scripts/backup.sh && docker compose down
   ```

4. **Move the data** where Kamal mounts it:

   ```bash
   sudo mkdir -p /var/lib/ajil/production && sudo mv api/pb_data backups /var/lib/ajil/production/
   ```

5. **Free ports 80 and 443** for kamal-proxy:

   ```bash
   sudo systemctl disable --now caddy
   ```

6. **Deploy** the version built in step 2. Its images are found, not rebuilt, so the deploy
   takes a minute:

   ```bash
   gh workflow run deploy.yml --ref v1.4.0 -f environment=production
   ```

Once it works ([step 8](#8-check-it-works)), remove what is left: the old checkout, Caddy
(`sudo apt remove caddy`), and the GHCR login (`docker logout ghcr.io`), which Kamal renews at
each deploy. Staging moves the same way, from its own checkout into `/var/lib/ajil/staging/`,
with `-f environment=staging` in step 6.

## When something is wrong

Run these from `backend/` on your own machine, with Kamal set up as in
[deploying.md](deploying.md#kamal-on-your-own-machine). Start here, with what is running and what
it said:

```bash
kamal details -c kamal/api.yml -d production
```

```bash
kamal app logs -c kamal/api.yml -d production
```

```bash
kamal proxy logs -c kamal/api.yml -d production
```

Use `admin.yml`, `app.yml` or `redirect.yml` instead of `api.yml` for the other services. The proxy is the
same for all of them.

**A deploy failed.** The workflow log under *Actions* shows the output of `deploy.sh`, and the
`==>` lines show which step stopped it. Before step 3 of [step 5](#5-let-github-deploy) nothing
has changed. After it, the previous api was started again, unless it was the first deploy. If
the back office or the app failed, the api is already on the new version, and the others still
run the previous one: re-run the deploy once the cause is fixed. `Permission denied (publickey)`
is the `authorized_keys` line or the `DEPLOY_*` secrets from [step 5](#5-let-github-deploy).

**A deploy fails at the pull.** The version was never built: its tag's build failed, or never
ran. Re-run it under the *Actions* tab. Or its images predate Kamal and lack the `service` label
Kamal checks: they cannot be deployed.

**`Deploy lock found`.** A deploy was interrupted while it held Kamal's lock. Once you are sure
no other deploy is running:

```bash
kamal lock release -c kamal/api.yml -d production
```

**A hostname answers with no certificate.** kamal-proxy asks for it on the first request. Look
at its logs, as above. A certificate that is never obtained is DNS, the firewall, or something
else already holding port 80 or 443 (`sudo ss -tlnp | grep -E ':(80|443) '`). Let's Encrypt
allows 5 failures per hostname per hour.

**An app loads but every API call fails.** Check which host the browser is calling: it is in
`/config.js` on both apps' domains, written from `API_URL` when their containers start, which
comes from the API's hostname in `api.<environment>.yml`. Fix it there and deploy again.

**Restart a service** without deploying, at the version it runs:

```bash
kamal app boot -c kamal/api.yml -d production --version <the version kamal app version shows>
```

The data is in `/var/lib/ajil/<environment>/`, outside every container, so nothing Kamal does
to the containers can lose it.
