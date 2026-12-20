# 0043 — A deploy does not run the check

**Status:** Accepted

**Supersedes** part of:

- [0033](0033-deploys-are-run-by-hand-from-a-version-tag.md): a tag pushed runs the check before
  it builds the images;
- [0042](0042-a-release-tags-and-deploys-from-one-form.md): a release runs the check before it
  tags a new version.

Those ADRs stand as they were accepted; where they disagree with this one, this one holds.

## Context

`check.yml` ran up to three times for one version: on the push to `main`, in the release before
the tag, and in the deploy before the images. A promotion or a rollback, whose images exist and
were checked when they were built, still waited for a full check before deploying. The check
is the longest part of a run, and it said again what the push to `main` had already said.

## Decision

**Neither `release.yml` nor `deploy.yml` runs the check.** A release tags the version and starts
the deploy at once; the deploy builds the images still missing and deploys them.

**The check runs where it ran before them**: on every push to `main` and on every pull request.
It gates nothing: whoever releases a new version looks first that it passed on `main`'s latest
commit. `check.yml` is no longer called by another workflow.

## Consequences

- A deploy starts at once, and a promotion or a rollback takes the time of the deploy alone.
- **Nothing stops a commit that fails the check from being tagged, built and deployed**, by the
  release or by a tag pushed by hand. Looking that the check passed is up to the person
  releasing. A tag pushed by hand on a commit outside `main` has never been checked at all.
- A release made while `main`'s check still runs deploys a commit whose result is not known yet.
