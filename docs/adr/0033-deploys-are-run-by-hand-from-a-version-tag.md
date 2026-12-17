# 0033. Deploys are run by hand, from a version tag, per service

Status: Accepted.

## Context

Production deployed on a `v*` tag pushed, and staging on every push to its branch. So nothing
said which version staging ran: a commit there had no name, and no user could say which code
they were looking at. And every deploy deployed every service, so fixing the back office meant
restarting the api, and rolling one service back meant rolling them all back.

## Decision

**Every deploy is a version, and a version is a `vX.Y.Z` tag**, in production and in staging
alike. A tag pushed runs the check and builds the four images, tagged with the commit and with the
version ([0032](0032-images-are-built-by-ci-and-pulled-from-ghcr.md)). It deploys nothing.

**A deploy is run by hand**, from the tag: *Actions > deploy > Run workflow*, or
`gh workflow run deploy.yml --ref v1.4.0`, naming the environment and ticking the services among
the api, the back office and the clients' app. The workflow refuses a run that is not on a
`vX.Y.Z` tag, and each GitHub environment's deployment rule only accepts `v*` tags, whatever the
workflow says. A tag ruleset lets only the owner create them.

**The redirects go with every deploy**, last, whatever else is deployed. They change only with
a domain, and deploying them every time means their hostnames always match the config of the
version deployed, with nothing to remember.

**Kamal deploys by version tag**: `--version v1.4.0`, the same image as the commit's. So
`kamal app version` names the version a service runs, and so does `KAMAL_VERSION`, which Kamal
sets in each container.

## Consequences

- A deploy has a name, on the commit, on the images and on the server, in every environment.
- Trying something on staging is two steps, a tag and a run, and spends a version number.
- Promoting is deploying the same tag to production: its images exist, so nothing is rebuilt.
  Rolling back is deploying the previous tag, for one service or all of them.
- The `staging` branch deploys nothing any more, and production has no branch either.
- Services can run different versions side by side. Nothing checks that they fit together: a
  version that changes the schema needs its api deployed first, or with the rest. `deploy.sh`
  deploys the api first when it is among the services.
- A deploy always installs the commit its images were built from, whatever was pushed since.
