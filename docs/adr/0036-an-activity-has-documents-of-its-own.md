# 0036 — An activity has documents of its own, apart from its steps' resources

**Status:** Accepted

## Context

Leaders print documents before running an activity: a map, cards, a score sheet. The only files
an activity had were its steps' resources, so a document used by the whole activity had to be
attached to one step, chosen at random.

`steps_resources` could have taken an optional `activity` beside its required `step`. Each record
would then have two owners to keep consistent, and the hook reclaiming a resource no step lists
would have to tell the two kinds apart.

## Decision

**`activities_documents` holds an activity's own files**: a name and a file, and the activity
they belong to, deleted with it. `activities.documents` lists them in order. Migration
`1794800000_activities_documents.go` adds both.

- The list does not cascade, unlike `activities.steps`: a cascade would delete the activity
  once its last document went. So nothing reclaims a document taken off the list: the editor's
  save deletes it, after the update that stops listing it.
- The editor picks them in *Préparation › Ressources*, with the same picker as a step's
  resources. They are uploaded with the save, in the same batch as the activity.
- The clients' app reads them as it reads a step's resources. The sheet lists them under
  *Documents à imprimer*, beside the stations. *Préparation › Matériel* lists them first under
  *Ressources*, before the steps' files.

## Consequences

- A file is either a step's or the activity's. Moving one from one to the other means uploading
  it again.
- The import does not write documents: a fiche's files still go to its steps.
- An old client ignores the new relation and does not show the documents.
