# 0037 — A catalogue material has one management mode, from a fixed list

**Status:** Accepted

## Context

Leaders preparing an activity need to know what becomes of each material afterwards: whether
to buy it again, put it away, keep it for recycling, or give it back to whoever lent it. That is
a property of the material, not of one activity's use of it, and it does not follow from the
category ([0034](0034-materials-have-a-fixed-category.md)): a sheet of paper and a pair of
scissors are both stationery.

## Decision

**`catalog_materials.management` is a select of one value**: `CONSUMABLE`, `REUSABLE`,
`RECOVERABLE` (gathered for recycling) or `BORROWED`, or empty for none. Migration
`1794900000_materials_management.go` adds it; every material written before has none.

- In the back office, `MaterialData.management` is the value or `null`. `materialMapper` reads
  and writes it as it does the category, and leaves it out of an update that does not carry it.
  The catalogue's add modal sets it, and a row changes it in place, as it changes the category.
- The clients' app reads it on the expanded catalogue material, with its name, onto
  `ActivityMaterial.management`. *Préparation › Matériel* shows it under each material, after
  the quantity.

## Consequences

- Changing the list is a migration, and the labels follow in both apps' locales. A value
  removed is emptied on the materials that had it, and an app that does not know a value shows
  none.
- The mode is the catalogue's: two activities cannot use the same material in two modes.
