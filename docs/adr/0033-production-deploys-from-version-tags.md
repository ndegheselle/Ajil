# 0033. Production deploys from version tags, staging from its branch

Status: Accepted.

## Context

Every environment deployed on a push to the branch named like it, so anything pushed to
`production` went live, with nothing to say which release it was. And `deploy.sh` deployed the
branch's head rather than the commit the workflow had built, so a push during a deploy made it
fail.

## Decision

**Production deploys on a `v*` tag pushed.** The workflow runs in the `production` GitHub
environment, whose deployment rule only accepts `v*` tags, and a tag ruleset lets only the
owner create them. The version also tags the images: `ajil-api:v1.4.0` beside
`ajil-api:<commit>`, the same image.

**Staging keeps deploying on a push to its branch**, so trying something out stays one push.

**The workflow deploys the commit it built**, passing it to `deploy.sh`
([0031](0031-kamal-deploys-each-service-behind-kamal-proxy.md)). By hand, `deploy.sh` takes a
tag or a commit.

## Consequences

- A release has a name, on the commit and on its images.
- Production has no branch any more.
- Rolling back production is deploying the previous tag by hand, or re-running its deploy.
- A deploy always installs the commit its images were built from, whatever was pushed since.
