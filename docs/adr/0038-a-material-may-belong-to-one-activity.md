# 0038 — A catalogue material may belong to one activity

**Status:** Accepted

## Context

Every name an activity's author types, or an import brings, joins the one materials catalogue
([0016](0016-materials-are-a-catalogue.md)), and every activity's picker offers it from then
on. Many of those names only make sense for the activity they were written for — *Épices à pain
d'épices*, *Carte du capitaine* — and they crowd every other picker.

A second, per-activity list of materials would split what an activity needs in two. The
catalogue's name is unique, whatever its case: a scoped name has to stay unique too, or the
same name could be two materials.

## Decision

**`catalog_materials.activity` is an optional relation to one activity.** Empty, the material
is common to every activity, as every material written before is. Migration
`1795000000_materials_activity.go` adds it. It does not cascade: deleting the activity leaves
the material, common from then on.

- **The editor's *Créer « … »* gives the new name to the activity being edited.** A material
  created from the catalogue's *Matériel* tab is common.
- **The import gives a name the catalogue lacks to the activity it imports**; a name the
  catalogue has is linked as it is.
- **The picker offers common materials and the activity's own.** Another activity's is offered
  once its whole name is typed — the catalogue refuses the name a second time, so this is the
  only way to use it — and picking it makes it common on save, since two activities now use it.
  The import does the same.
- **The catalogue's *Matériel* tab shows each material's activity**, and gives it to another
  activity, or to all of them.

The scope is the back office's: the backend does not refuse a link to another activity's
material, and the clients' app does not read it.

## Consequences

- The name stays unique across the catalogue: a name given to one activity cannot be created
  again for another, only shared.
- A material given back to one activity in the catalogue is not taken off the other activities
  already using it; it is only no longer offered to new ones.
