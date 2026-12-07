# 0027. Preparation is a block of the planning, holding copies of the material it covers

Status: Accepted.

## Context

The design puts preparation in an event: its *Préparation* tab (B15) lists tasks drawn from the
event's activities, each with a responsable and a due date. None of that exists. Events do not
open, and a block of the planning is saved alone, on a date.

What a user does need today is to buy and gather the material of the activities they planned,
before they run them: often on another day, in one trip for several activities. The only place it
showed was the activity's *Préparation* (A05), whose ticks were kept in memory, per activity. The
same activity planned twice shared one list, and nothing said when the material would be bought.

The material itself is not stable. An activity's material is a link record — a catalogue material
and a quantity in words — and importing the fiche again replaces those records
([ADR 0026](0026-fiches-are-imported-from-a-zip-written-at-the-source.md)): their ids change. The
catalogue material keeps its id.

## Decision

**A preparation is a third kind of block** (`planned_blocks.kind`: `ACTIVITY`, `TIME`,
`PREPARATION`), named freely: the name says whether it is buying, gathering or printing, so there
is no kind of preparation. It sits on the planning like any block, at a time, for a length.

**Its checklist is `planned_preparation_items`**: one record per line of material — the activity's
own, or a workshop's — of an activity block planned after it. A line is **copied when it is
linked**: its label, its quantity, its workshop's name, and the catalogue material's id. Editing
or importing the activity again changes no checklist, as renaming it changes no block's label.

- **The activities a preparation can be linked to** are the activity blocks starting after it
  and less than 30 days later.
- **A line is linked once per preparation** (a unique index), and any number of preparations can
  link it: bought on Thursday, packed on Friday.
- **Ticking an item is saved**, on the item. It changes no stock.
- **Deleting either block deletes its items.** A block running another activity loses them (a
  hook): they described the first one. A block whose activity is deleted keeps them, as it keeps
  its label.
- **A hook checks** that an item's two blocks are its user's, the first a preparation and the
  second not: the collection's rules only check the item's own user.

A05 lists the material and no longer ticks it.

## Consequences

- Preparation works without events. When events exist, a preparation block belongs to one like
  any other block; tasks given to someone (B19, C02) are still to design on top of it.
- A checklist does not follow its activity: material added after linking does not appear until
  it is linked, and a line renamed in the catalogue shows its old name. Comparing catalogue ids
  can say *nouveau*; it is not built.
- Quantities are words, so they cannot be added up. The catalogue id lets a shopping list group
  the same material across activities; it is not built either.
- Linking writes one record per line, not in one batch: a failure part way leaves what was
  written, and the sheet reads it again. The unique index keeps a second try from duplicating.
