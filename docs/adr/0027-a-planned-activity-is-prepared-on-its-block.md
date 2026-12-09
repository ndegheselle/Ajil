# 0027. A planned activity is prepared on its own block, its checklist read from the activity

Status: Accepted. Replaces the earlier 0027, where preparation was a third kind of block holding
copies of the material of the activities after it.

## Context

The design puts preparation in an event: its *Préparation* tab (B15) lists tasks drawn from the
event's activities, each with a responsable and a due date. None of that exists. Events do not
open, and a block of the planning is saved alone, on a date.

What a user needs today is to know, for each activity they planned, whether it is ready to run:
its material bought or gathered, and the set-up done. The earlier decision made preparation a
block of its own — *Courses*, *Rassembler le matériel* — linked to the activities after it. It
answered *what do I buy on Thursday*, but the planning could not say whether Saturday's activity
was ready, a line had to be linked before it could be ticked, and the set-up steps had no place.

The material itself is not stable: importing a fiche again replaces its material records
([ADR 0026](0026-fiches-are-imported-from-a-zip-written-at-the-source.md)), whose ids change. A
material's name, quantity and workshop survive; so does a step's title.

## Decision

**A planned activity's checklist is on its own block.** Its lines are **read from the activity**
each time: its own material, each workshop's, then its steps of kind `PREPARE` — by title, or
their first action. Nothing is linked.

**`planned_preparation_items` holds the lines ticked**: one record per line ticked on an activity
block, with its kind (`MATERIAL` or `SETUP`), its label, its workshop, its quantity and its
catalogue material. **A record's existence is the tick**: unticking deletes it.

- **A line is one per block by its kind, workshop and label** (a unique index). Matching on these,
  not on ids, keeps the ticks across an import of the fiche.
- **A hook checks** that an item's block is its user's and an activity block: the collection's
  rules only check the item's own user.
- **Deleting the block, or giving it another activity, deletes its items** (cascade, and a hook):
  they ticked the first activity's lines. A block whose activity is deleted keeps them.
- **The planning shows where each activity stands**: not prepared, ready — every line ticked, or
  nothing to prepare —, started or done. Runs win
  ([ADR 0028](0028-a-planned-activity-is-done-when-a-run-from-it-is.md)): a started activity is
  started however much of it is ticked.
- **The `PREPARATION` kind is gone.** Migration `1794500000_preparation_on_the_activity_block`
  moves what the old preparations had ticked onto the activity blocks they covered, drops what
  was not ticked, then deletes the preparation blocks. `planned_blocks.kind` is `ACTIVITY` or
  `TIME`.

A05 still lists the material and the set-up without ticking them: the activity is not planned
there.

## Consequences

- A line renamed in the activity reads as not ticked; the old tick stays in the backend, unread,
  until the block is removed or given another activity.
- Readiness costs the planning a read of the period's ticked lines and of its activities, beside
  its runs: one batch each, per period shown.
- Preparing several activities in one trip — a shopping list across them — is not built. The
  catalogue material on each item would let one group the same material; quantities are words and
  do not add up.
- Ticking changes no stock.
