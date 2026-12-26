# 0044 — An activity stores its play time

**Status:** Accepted

**Supersedes** part of [0041](0041-an-activity-keeps-only-what-is-used.md): the removal of the
duration kept on the activity.

## Context

The catalogue filters on how long a game is played: up to 30 minutes, 31 to 60, or more. That time
is the sum of the steps', and the list is filtered and paginated by the backend, whose filters
cannot add up a relation. 0041 removed the stored duration because nothing read it.

## Decision

`activities.play_duration` holds the sum of the durations of the steps that do not prepare the
game. A hook recomputes it whenever a step or the activity is written, and overwrites what a
client sends. The sheets go on adding the steps up themselves.

## Consequences

- The column is derived: a write that goes around the record hooks, such as SQL in a migration,
  has to recompute it.
- The preparation time and the total are not stored: nothing filters on them.
