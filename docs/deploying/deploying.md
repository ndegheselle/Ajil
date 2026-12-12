Deploy production by pushing a version tag, and staging by pushing its branch, from your own
machine:

```bash
git tag v1.4.0 && git push origin v1.4.0
```

```bash
git push origin main:staging
```

The workflow builds the four images, pushes them to GHCR tagged with the commit, and deploys
them with Kamal ([first-setup.md, step 5](first-setup.md#5-let-github-deploy)). A commit is built
once: tagging a commit `staging` already runs deploys the very images staging tested. A version
tag also tags the images, `ajil-api:v1.4.0` beside `ajil-api:<commit>`.

`pb_data` is backed up before every deploy and the certificates are untouched, so a deploy is
safe to run whenever. The api is down for a few seconds; the back office and the app are not.

## Kamal on your own machine

Pushes deploy without it. You need it to deploy by hand, to run a command in a container, or to
read the logs. Kamal is a Ruby gem; on Windows, install it in WSL:

```bash
gem install kamal -v 2.12.0
```

The version is the one [deploy.yml](../../.github/workflows/deploy.yml) installs. Every Kamal
command runs from `backend/`, and names its service with `-c` and its environment with `-d`:

```bash
kamal app logs -c kamal/api.yml -d production
```

The config reads three values from your shell, the ones the workflow takes from the GitHub
environment's secrets. Export them first:

```bash
export DEPLOY_HOST=<server-ip> DEPLOY_USER=lestrade
```

```bash
export KAMAL_REGISTRY_PASSWORD=<a GitHub token>
```

Kamal connects with your own SSH key, so it must be in the user's `~/.ssh/authorized_keys` on
the server, as it is after [first-setup.md, step 2](first-setup.md#2-create-a-user-and-lock-down-ssh).
The token is only needed by the commands that pull an image, such as a deploy. Create it on
GitHub, under *Settings > Developer settings > Personal access tokens > Tokens (classic)*, with
the `read:packages` scope only. Fine-grained tokens cannot read packages.

## Deploy by hand

The same script as the workflow, so it skips the check, and it only works for a commit the
workflow has already built. From `backend/`, with a tag or a commit your checkout has:

```bash
sh scripts/deploy.sh production v1.4.0
```

```bash
sh scripts/deploy.sh staging origin/staging
```

## Roll back

Production rolls back by deploying the previous tag by hand, as above, or by re-running that
tag's deploy in the *Actions* tab. Its images are still in GHCR, so nothing is rebuilt. Staging
rolls back by pushing the older commit to its branch:

```bash
git push --force origin <commit>:staging
```

Either way, the database keeps the schema of the newer version. To bring it back too, restore
the backup taken before it ([first-setup.md, step 9](first-setup.md#restore-a-backup)).

A version from before the redirect service (`backend/kamal/redirect.yml`) gives the bare domain
to the app, and its `lubriciel.ovh` names to the app, the back office and the api: kamal-proxy
refuses them while the redirect service holds them. Remove the redirect
service first, from `backend/`; the next deploy of a newer version brings it back:

```bash
kamal app remove -c kamal/redirect.yml -d production
```

## Change a domain

The hostnames are in `backend/kamal/<service>.<environment>.yml`. The API's is also the
`API_URL` both apps write to their `config.js` when they start, so changing it changes theirs.
A hostname that only redirects, a bare domain or another domain, is listed in
`redirect.<environment>.yml` with its rule, and is served by nothing else.
Point DNS at the server first, then commit and deploy: kamal-proxy gets the new certificates on
its own. No rebuild is needed.
