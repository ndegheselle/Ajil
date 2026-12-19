# 0041 — An activity keeps only what the apps use

**Status:** Accepted

## Context

The activity sheet template asked for some thirty fields, and the schema took them all
([0015](0015-activity-attributes-grouped-by-family.md)). A review of which ones the apps read
found three kinds of waste:

- fields the author fills in and no user ever sees: the age variants, the supervision notes, the
  place's requirements;
- fields that say again what another one says: the leader effort and the cross supervision
  beside the number of leaders.

Every field costs the author time on each activity, and costs code on both apps. So the activity
keeps a field only if an app shows it, filters on it, or computes from it.

## Decision

**One `notes` field holds the free text the sheet has no other place for.** It replaces
`age_variants`, `supervision_notes` and `conditions`, and starts empty: what the three held is
not carried over. The app shows the notes on the sheet, under its details. An import writes the
fiche's supervision notes there.

**Supervision is the number of leaders.** `host_effort` and `cross_supervision` go; anything
finer is written in the notes.

Migration `1795100000_activities_notes.go` makes the change.

## Consequences

- The author has fewer fields to fill in, and the app shows everything the author writes.
- **The change is not backward compatible**, against the
  [database standard](../../standards/writting/database.md): an app built before it still asks
  for the columns that went. It shipped in one release, with both apps.
- What the dropped columns held is lost. A rollback is a new migration, and it brings the
  columns back empty.
