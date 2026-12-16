# 0035 — A step names the stations it runs

**Status:** Accepted

## Context

An activity's stations (once called *ateliers*) were listed on the sheet apart from its steps.
During a run, the leaders hold different stations at the same time, and each needed theirs
without leaving the guided mode for the sheet. Nothing said which step runs which station.

The link could sit on the station (the steps it is run in) or on the step (the stations it runs).
A step already names its resources and tips, and the editor edits a step in a modal of its own.

## Decision

**`activities_steps.workshops` is a relation to many `activities_workshops`**, empty by default.
Migration `1794700000_steps_workshops.go` adds it, without cascade: a station deleted from the
backend only drops out of the list.

- The editor picks a step's stations among the activity's, in the step's modal. Removing a
  station takes it off every step. The save writes the stations before the steps, so a step only
  ever names a station that exists.
- The clients' app expands `steps.workshops` shallow, and reads it as `StepStation`s, an id and a
  name. `stationsOf` finds them whole — challenges and material included — among the activity's
  own stations, in the activity's order. The guided mode lists them under the step, and opens one
  in a sheet over it.

## Consequences

- A station appears once per step that names it, and the step's order says when it runs.
- The collection is still `activities_workshops`, and the code still says *workshop*: only the
  wording changed.
- An old client ignores the new relation; it keeps listing the stations on the sheet only.
