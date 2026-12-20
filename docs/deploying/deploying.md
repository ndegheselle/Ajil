Every deploy is a version. The release workflow tags it and deploys it, from one form: *Actions >
release > Run workflow*, from `main`. Give the version, choose the environment, and tick the
services ([ADR 0042](../adr/0042-a-release-tags-and-deploys-from-one-form.md)). Or with the GitHub CLI:

```bash
gh workflow run release.yml -f version=v1.4.0 -f environment=staging
```

```bash
gh workflow run release.yml -f version=v1.4.0 -f environment=production -f api=false -f admin=true -f app=false
```

A new version is tagged on `main`'s latest commit. A version that exists already is deployed as
it is: nothing is tagged again. Either way, the release then starts the
*deploy* workflow on the tag, which builds the images still missing and deploys. Follow that second
run under *Actions > deploy*: the release itself deploys nothing, since only a tag may.

**Neither the release nor the deploy runs the check**
([ADR 0043](../adr/0043-a-deploy-does-not-run-the-check.md)). The check runs on every push to
`main`: see that it passed on `main`'s latest commit, under *Actions > check*, before you
release a new version.

## Tag and deploy by hand

What the release does, in two steps, from your own machine. It is also how to tag a commit other
than `main`'s latest:

```bash
git tag v1.4.0 && git push origin v1.4.0
```

Pushing the tag builds the four images, tagged with the commit and with the
version, and deploys nothing. Then, once it is done, deploy from *Actions > deploy > Run
workflow*: choose the tag under *Use workflow from*, the environment, and tick the services. Or
with the GitHub CLI:

```bash
gh workflow run deploy.yml --ref v1.4.0 -f environment=staging
```

All three services are ticked unless you untick them. The redirects are deployed every time,
last ([ADR 0033](../adr/0033-deploys-are-run-by-hand-from-a-version-tag.md)). A run from anything
but a `vX.Y.Z` tag fails at once. A run started while the tag's build is still going waits for it,
and finds its images: nothing is built twice ([first-setup.md, step 5](first-setup.md#5-let-github-deploy)).

**Promote** a version by deploying the same version to production, with the release or from the
tag. Its images are the ones staging ran.

**Deploy the api first** when a version changes the schema, or with the services that need it.
Services may run different versions, and nothing checks that they fit together.

`pb_data` is backed up before every deploy of the api and the certificates are untouched, so a
deploy is safe to run whenever. The api is down for a few seconds; the back office and the app
are not.

## Kamal on your own machine

The workflow deploys without it. You need it to deploy by hand, to run a command in a container, or
to read the logs. Kamal is a Ruby gem; on Windows, install it in WSL:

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

The same script as the workflow, and it only works for a version the workflow has already
built. From `backend/`, with the tag fetched (`git fetch --tags`), and the
services after it, all three when none is named:

```bash
sh scripts/deploy.sh production v1.4.0
```

```bash
sh scripts/deploy.sh staging v1.4.0 admin app
```

## Roll back

Deploy the previous version, for the services that need it: with the release, which deploys an
existing version as it is, from its tag, or by hand. Its images are still in GHCR, so nothing is
rebuilt.

A run from a tag uses the workflow as it was at that tag. A tag from before deploys were run from
Actions, `v1.0.0` among them, has a workflow that deploys nothing when run: deploy it
[by hand](#deploy-by-hand).

The database keeps the schema of the newer version. To bring it back too, restore the backup
taken before it ([first-setup.md, step 9](first-setup.md#restore-a-backup)).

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
Point DNS at the server first, then commit, tag and deploy the services whose hostname changed;
the redirects go with any of them, and both apps with the API's. kamal-proxy gets the new
certificates on its own. No code changes.
