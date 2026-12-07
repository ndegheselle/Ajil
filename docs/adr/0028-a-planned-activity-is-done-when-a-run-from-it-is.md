# 0028. A planned activity is done when a run started from its block is finished

Status: Accepted.

## Context

The planning said what was planned, never what was done: a block of last week looked the same
whether the activity ran or not. The guided mode already records every run in
`user_activity_history`, started then finished, and the step it was left at
([follow-up](../business/follow-up.md#differs-from-the-design)). It was opened only from the
activity's sheet, so no run knew which planned block it was for.

A state could be a field of the block, set by the guided mode. Then the block and the history
would say the same thing twice, written by two requests from the phone, and a failure between
them would leave them disagreeing.

## Decision

**A run started from the planning carries its block** (`user_activity_history.block`, a relation
to `planned_blocks`). It is set once, when the run is created, and the run is otherwise the same
as one started from the sheet.

**A planned activity's state is read from its runs, never stored.** *Terminée* when one of them
is finished; *En cours* when the latest is still started, which the block's sheet resumes at its
step; *Prévue* with none. Finished wins: starting an activity again does not undo that it was
done. The planning reads the runs of the activity blocks of the period it shows, alongside the
blocks.

**The link outlives what it points at**, in both directions: deleting the block keeps the run in
the history (no cascade), and a block given another activity has its runs unlinked (a hook), since
they ran the first one. A hook refuses a run whose block is not its user's, or runs another
activity.

## Consequences

- There is one record of what was done: the history. The planning and *Historique* cannot
  disagree.
- A run started from the sheet, for an activity that was also planned, does not mark the block:
  the app cannot tell which block it was for.
- A block is only *Terminée* once its run reaches *Terminer*: an activity run without the guided
  mode stays *Prévue*.
- The planning makes one more request per period shown, for the runs of its activity blocks.
