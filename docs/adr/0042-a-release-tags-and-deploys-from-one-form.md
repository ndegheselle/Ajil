# 0042 — A release tags a version and deploys it, from one form

**Status:** Accepted

**Supersedes** part of [0033](0033-deploys-are-run-by-hand-from-a-version-tag.md): the tag is no
longer pushed by hand from the owner's machine before a deploy, though it still can be, and no
tag ruleset keeps the owner the only one to create a version.

That ADR stands as it was accepted; where it disagrees with this one, this one holds.

## Context

A deploy took two steps on two sides: tag the commit and push the tag from a clone, then run
`deploy.yml` from the tag in GitHub. The first needs a machine with the repository and the right
to create `v*` tags, which only the owner has. An agent working on the repository could not
release: it may push its own branch and nothing else.

A run started from `main` cannot deploy itself: each GitHub environment only accepts runs from a
`v*` tag (0033), and that rule is what keeps an untagged commit off the servers.

## Decision

**`release.yml` takes a version, an environment and the services, and does the rest.** Run by
hand from `main` (*Actions > release > Run workflow*), it:

1. refuses a run that is not on `main`, a version that is not `vX.Y.Z`, and a form with no
   service ticked;
2. when the version is new, runs `check.yml`, then tags the commit the run is on;
3. when the version exists already, checks and tags nothing, and deploys that tag as it is: a
   promotion or a rollback is the same form;
4. starts `deploy.yml` on the tag, with the environment and the services. That run builds the
   images still missing and deploys, exactly as a run started by hand from the tag.

**The release deploys nothing itself.** It starts a run on the tag, so the environments' rule
stays as it was: only a `v*` tag deploys.

**The tag is created, and `deploy.yml` started, with the run's own token**, with no secret to
keep. A push made with that token starts no workflow, so the new tag builds nothing on its own;
starting a run with it is the exception, and the deploy run started on the tag does the build.
**The tag ruleset goes**: it let only the owner create `v*` tags, and the run's token is not the
owner. Keeping it would have meant a token of the owner's stored as a secret, for a guard the
release form takes away anyway: whoever may run it creates a version.

Pushing a tag by hand and running `deploy.yml` from it still works. It stays the way to tag a
commit other than `main`'s latest.

## Consequences

- A release is one form, from anywhere GitHub opens.
- **Anyone with write access to the repository can now tag a version**, with the form or by
  pushing a tag. Before, only the owner could. Running `deploy.yml` from an existing tag was
  already open to them.
- **Nothing stops a version tag from being moved or deleted** by someone with write access. A
  moved tag would deploy other code under the same version: a version is trusted to stay where
  it was put.
- A release shows as two runs: `release`, then `deploy` on the tag. The deploy's result is on
  the second; the first only says it started it.
- A new version is checked twice: by the release, before it is tagged, and by the deploy. Only
  the images of the services deployed are built; the others are built the first time they are.
- A version is tagged on `main` only. A fix to an older version is tagged by hand.
