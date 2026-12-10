Deploy production by pushing a version tag, and staging by pushing its branch, from your own
machine:

```bash
git tag v1.4.0 && git push origin v1.4.0
```

```bash
git push origin main:staging
```

The workflow builds the four images, pushes them to GHCR tagged with the commit, and the server
pulls them. A commit is built once: tagging a commit `staging` already runs deploys the very
images staging tested. A version tag also tags the images, `ajil-api:v1.4.0` beside
`ajil-api:<commit>`.

Or by hand on the server, from that environment's checkout, with a tag or a commit. Without one,
it deploys the head of the branch named like the environment, which only staging has. It is the
same script the workflow runs, so it skips the check, and it only works for a commit the
workflow has already built:

```bash
sh ~/Aventurette-web/backend/scripts/deploy.sh v1.4.0
```

```bash
sh ~/Aventurette-staging/backend/scripts/deploy.sh
```

Every container restarts on its new image. `api/pb_data` is backed up first and the
certificates are untouched, so a deploy is safe to run whenever.

**Roll back** production by deploying the previous tag by hand, as above, or by re-running that
tag's deploy in the *Actions* tab. Its images are still in GHCR, so nothing is rebuilt. Staging
rolls back by pushing the older commit to its branch:

```bash
git push --force origin <commit>:staging
```

After changing `API_DOMAIN` in `.env`, recreate both apps so they write it to their `config.js`
again. No rebuild is needed:

```bash
docker compose up -d app admin
```

`deploy.sh` keeps the commit it deployed as `VERSION` in `.env`, so a `docker compose` command
run by hand uses the images that are running.
