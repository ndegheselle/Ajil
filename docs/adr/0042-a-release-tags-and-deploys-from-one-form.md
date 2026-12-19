# 0042 — A release tags a version and deploys it, from one form

**Status:** Accepted

**Supersedes** part of [0033](0033-deploys-are-run-by-hand-from-a-version-tag.md): the tag is no
longer pushed by hand from the owner's machine before a deploy, though it still can be.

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

**The tag is created, and `deploy.yml` started, with `RELEASE_TOKEN`**, a token of the owner's.
The tag ruleset lets only the owner create `v*` tags, and the workflow's own token is not the
owner. A tag created with the workflow's own token would not start `deploy.yml` either.

Pushing a tag by hand and running `deploy.yml` from it still works. It stays the way to tag a
commit other than `main`'s latest.

## Consequences

- A release is one form, from anywhere GitHub opens.
- **Anyone with write access to the repository can now tag a version**, since anyone who may run
  a workflow can run this one, with the owner's token. Before, only the owner could. Running
  `deploy.yml` from an existing tag was already open to them.
- The owner keeps a token in the repository's secrets, and renews it when it expires. A release
  fails at its tag or its deploy step, saying so, when the token is missing.
- A release shows as two runs: `release`, then `deploy` on the tag. The deploy's result is on
  the second; the first only says it started it.
- Because the token is the owner's, the tag it creates also starts `deploy.yml` as a pushed tag
  does: one run builds every image, and the deploy started by the release waits for it, then
  finds them. A new version is checked three times: by the release, the pushed tag, and the
  deploy. That costs minutes, not correctness.
- A version is tagged on `main` only. A fix to an older version is tagged by hand.
