# 0034 — A catalogue material has one category, from a fixed list

**Status:** Accepted

## Context

The materials catalogue ([0016](0016-materials-are-a-catalogue.md)) grows with every activity
written or imported, and the back office listed it as one alphabetical run of pages. Finding what
the catalogue already holds before adding a name meant searching for every spelling of it.

A category could be a collection of its own, written in the back office like the tags, or a
fixed list in the schema. The categories are few and change rarely, and a collection would add a
screen, a relation to expand and a delete that has to clear every material using it.

## Decision

**`catalog_materials.category` is a select of one value**: `SPORT`, `GAMES`, `STATIONERY`,
`CRAFT`, `KITCHEN`, `COSTUME`, `NATURE`, `MEDIA` or `OTHER`, or empty for none. Migration
`1794600000_materials_category.go` adds it; every material written before has none.

In the front, `MaterialData.category` is the value or `null`; `materialMapper` reads the empty
string as `null` and writes it back so, and leaves the field out of an update that does not
carry it, so renaming a material keeps its category.

The catalogue's materials tab filters on one category, on the materials with none, or on all of
them, each page by page. A material is added through a modal, a name and a category, rather than
from the search field; a row's category is changed in place.

## Consequences

- Changing the list is a migration, and the labels follow in the catalogue's `locales/`. A value
  removed is emptied on the materials that had it.
- The clients' app does not read the category: it is the back office's way to sort the catalogue.
- The activity editor's picker still offers the catalogue by name, not by category.
