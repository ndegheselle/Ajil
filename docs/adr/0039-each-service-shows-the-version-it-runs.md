# 0039. Each service shows the version it runs

Status: Accepted.

## Context

Every deploy is a version tag, and services can run different versions side by side
([0033](0033-deploys-are-run-by-hand-from-a-version-tag.md)). Nothing in the apps said which. A
user reporting a bug, or an admin checking a fix went out, could not tell what code they were
looking at, nor whether the back office and the api they used matched.

## Decision

**The version is read when a container starts, not built in.** A commit's images are built once
and deployed to every environment ([0032](0032-images-are-built-by-ci-and-pulled-from-ghcr.md)),
and a commit can be tagged after it is built, so an image cannot know its version. Kamal deploys
by the version tag and sets it in every container as `KAMAL_VERSION`. The commit can be built in:
the deploy workflow passes it to each Dockerfile, which sets `APP_COMMIT`.

**The back office and the clients' app read both from `config.js`**, which their containers
already write as they start, beside the API's URL. **The api answers `GET /api/version`** with
both, to anyone, signed in or not, and logs them as it starts.

**Each app shows its own**: the back office at the foot of its menu, beside the api's, since the
two are the pair most likely to drift apart; the clients' app at the foot of *Mon espace*. Outside
a deploy, under the dev servers or `backend/compose.yml`, there is no version, and they say so.

## Consequences

- What a user sees names a tag, and the tag a commit.
- `config.js` is served `no-cache` and read once, as the page loads, with the bundle it loads.
  So the version shown is the one of the code that runs, even in a tab left open across a deploy.
- The version of the api is public. It tells nothing a request to it could not.
- A native build of the clients' app has no `config.js`. It reads `--dart-define=APP_VERSION`
  and `APP_COMMIT`, which no build sets yet: store builds are not part of the deploy.
- Images built before this have no commit: they show their version alone.
