# 0032. The images are built by CI and pulled from GHCR

Status: Accepted.

## Context

`deploy.sh` built the four images on the server, from its checkout. The Flutter and Vite builds
are the heaviest thing the server does: two at once could run it out of memory, so the workflow
ran one deploy at a time. Each environment built its own images, so production never ran the
build staging had tested, and rolling back meant building an old commit again.

The API URL was compiled into the app and admin bundles, so an image could only ever serve the
environment it was built for.

## Decision

**The API URL is read when a container starts.** The app and admin images write `config.js`
from their `API_URL` environment variable, and both apps read it before anything else. The dev
server, the tests and native builds keep `VITE_API_URL` and `--dart-define=API_URL`. No image
names an environment.

**The deploy workflow builds the images, once per commit.** It pushes each to
`ghcr.io/ndegheselle/ajil-<service>:<commit>`, and skips a commit already there, so
pushing to production a commit staging runs deploys the very same images.

**The server only pulls.** Kamal deploys the commit the workflow built, pulling the images
tagged with it ([0031](0031-kamal-deploys-each-service-behind-kamal-proxy.md)). `compose.yml`
keeps `build:`, so a dev machine still builds them itself, tagged `local`, for a smoke test.

GHCR rather than another registry: it comes with GitHub, the workflow pushes with its own
token, and a package linked to the repository shares its access.

## Consequences

- A deploy is a pull and a restart: faster, and the server needs no memory for builds.
- Rolling back is deploying an older commit; its images are still in GHCR.
- The images are private, like the repository. Kamal logs the server in to GHCR at each deploy
  with the deploy job's token, so the server keeps no token of its own.
- The server never builds, its first start included: a manual run of the workflow builds the
  images of a commit without deploying it.
- Every deploy restarts every container, since every commit gets new tags.
- GHCR keeps every commit's images. Nothing prunes them yet.
- Deploys run one at a time, so that one commit is never built twice.
