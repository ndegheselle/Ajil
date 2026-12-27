# 0045 — The editor suggests near duplicates of a new material

**Status:** Accepted. Partly supersedes [0038](0038-a-material-may-belong-to-one-activity.md):
another activity's material is also offered when the typed name is close to it.

## Context

The editor told names apart by case only: *echelle* could be created beside *Échelle*, and
*Cordes* beside *Corde*.

## Decision

- **Two names are the same whatever their case, accents, ligatures and spacing.** The editor
  neither offers to create the second spelling nor needs it typed exactly to find the first.
- **A close name is suggested before creating**: one typing mistake apart from four letters on,
  two from eight. Another activity's own material is suggested too, and picking it makes it
  common, as in 0038.
- **The check is the editor's.** The backend's index, the import and the catalogue's *Matériel*
  tab are unchanged.

## Consequences

- Creating a close but distinct name stays possible, with a click rather than *Entrée*.
- Duplicates can still come from the import or the catalogue tab, and existing ones are left.
- Another activity's material shows before its whole name is typed, when the name is close.
