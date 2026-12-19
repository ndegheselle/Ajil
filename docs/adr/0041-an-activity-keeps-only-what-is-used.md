# 0041 — An activity keeps only what the apps use

**Status:** Accepted

**Supersedes** part of:

- [0014](0014-activity-tags-are-one-collection.md): the six `DEVELOP_*` kinds and
  `development_tags`, the `IDEAL_FOR` kind, and one relation per family;
- [0015](0015-activity-attributes-grouped-by-family.md): the columns of the families that went,
  and a family reading its tags from relations of its own;
- [0017](0017-an-activity-is-saved-in-one-batch.md): the order of a save, which no longer lists
  children nor waits for a cascade;
- [0026](0026-fiches-are-imported-from-a-zip-written-at-the-source.md): the time to gather the
  material, added with the import;
- [0035](0035-a-step-names-the-stations-it-runs.md): the stations in the activity's order;
- [0036](0036-an-activity-has-documents-of-its-own.md): the documents in the activity's order,
  `activities.documents`, and a collection for documents apart from the steps' resources.

Those ADRs stand as they were accepted; where they disagree with this one, this one holds.

## Context

The activity sheet template asked for some thirty fields, and the schema took them all
([0015](0015-activity-attributes-grouped-by-family.md)). A review of which ones the apps read
found three kinds of waste:

- fields the author fills in and no user ever sees: the age variants, the supervision notes, the
  place's requirements;
- fields that say again what another one says: the leader effort and the cross supervision
  beside the number of leaders, the detailed places beside inside and outside, an imaginary
  rule of *none* beside an empty list of universes;
- fields nothing reads at all: the six development axes, and when a step ends.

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

**The development axes and a step's end criteria go.** `development_tags` goes, and with it the
six `DEVELOP_*` tag kinds and their tags, which nothing could link any more. A step loses
`end_criteria` and `end_criteria_other`. An import leaves out the fiche's development axes, its
end criteria, and a glossary's tags of a kind the app no longer keeps. Migration
`1795200000_activities_unused_fields.go` makes the change.

**Inside and outside say where an activity happens.** The detailed places (`locations`) go, and
the catalogue's place filter is *Tous*, *Intérieur* or *Extérieur* alone. A user's default places
(`users.defaultLocations`) go with them, since they only filtered on an activity's: the profile
holds ages and a number of children. Migration `1795300000_activities_without_locations.go` makes
the change.

**No universe is no imaginary world.** The imaginary rule loses `NONE`, which said it a second
time: it is `ADAPTABLE`, `REQUIRED`, or unset for an activity with no universe. An import reads a
fiche's `NONE` as unset, and warns of a missing rule only when the fiche names a universe.
Migration `1795400000_imaginary_rule_without_none.go` makes the change.

**An activity's durations are its steps'.** Both apps add them up, so the sum kept on the
activity (`duration`), and the hook that kept it, go. The time to gather the material
(`gather_duration`, which [ADR 0026](0026-fiches-are-imported-from-a-zip-written-at-the-source.md)
added with the import) goes too: the steps that prepare the game say how long preparing takes,
and an import leaves the fiche's `gatherDuration` out. Migration
`1795500000_activities_without_durations.go` makes the change.

**A step's description is optional, and only a free step has a title.** A step that is its
actions alone left the author writing a filler, and the import copying the title into it. The
set-up and the conclusion are named after their kind, which their title only repeated: the
editor asks the title of a free step alone, and the titles of the others are cleared. Migration
`1795600000_steps_titled_when_free.go` makes the change.

**An activity links its tags through one relation, `tags`.** Three kinds are left: themes,
universes and goals. A workshop's practices were a fixed list beside the themes, and say the
same: each becomes a THEME tag (*Cuisine*, *Musique*…). What an activity is ideal for is one of
its goals: the `IDEAL_FOR` tags turn GOAL, or merge into the GOAL tag of the same slug. With
one relation per family gone, the kind of a tag is its own `type` alone, and the hook that
checked each relation against its kinds goes. A family takes the tags of its kind; the back
office writes `tags` only with the three families that share it, so a save of one family does
not unlink the others' tags. The catalogue's practice filter becomes a theme filter, over the
THEME tags. An import reads a fiche's practices as their themes, and its *ideal for* as goals.
Migration `1795700000_activities_one_tags_relation.go` makes the change.

**A relation is held by the child alone.** A step, a material, a station and a document name
their activity, and a resource its step; the activity no longer lists them (`activities.steps`,
`materials`, `workshops`, `documents`), nor a step its resources (`activities_steps.resources`).
The lists said again what `activity` and `step` say, and could disagree with them. They also
cascaded onto their holder, which is why a save had to update the activity before deleting a
step, and why a hook deleted a step's unlinked resources: both go. The apps read the children
through `_via_` expands. A list also kept the order: a step gets an `order`, filled from its
place in the list, which the editor rewrites as steps are placed. Materials, stations and files
have no order of their own: both apps list them by name. A save deletes the files dropped from
a step that stays; deleting a step takes its files with it. An import deletes the old children
first, then writes the new ones. Migration `1795800000_activities_one_way_relations.go` makes
the change.

**An activity's files are one collection, `activities_files`.** A file names its activity, and
the step it is a resource of; one naming no step is a document of the activity. Documents and
resources were the same record, a name and a file, in two collections, and
[0036](0036-an-activity-has-documents-of-its-own.md) kept them apart only to give each one
owner. Now that the child holds the relation, a file holds both, and the editor writes one kind
of record: the save gives a picked file the activity, and the step whose list it sits in. A
stored resource renamed is saved, as a document was; before, only a new one was written. The
activity reads its documents as the files naming no step; a step reads its own. Migration
`1795900000_activities_one_files_table.go` renames `activities_documents`, so the documents'
stored files stay where they are, and copies each resource into it under the same id, with its
step's activity and its stored file. A resource with no file is not copied: nothing showed it.

## Consequences

- The author has fewer fields to fill in, and the app shows everything the author writes.
- **The change is not backward compatible**, against the
  [database standard](../../standards/writting/database.md): an app built before it still asks
  for the columns that went. It shipped in one release, with both apps.
- What the dropped columns held is lost. A rollback is a new migration, and it brings the
  columns back empty.
- A file still cannot move between a step and the documents in the editor: it is picked again.
  The record could now take it, by changing its `step`.
