# Catalogue

The first tab: find an activity by searching, filtering, or browsing the favourites, one's own
creations and what others shared. Every entry opens the same [activity sheet](activity-sheet.md).

| Screen | | Status |
|---|---|---|
| A01 | *Catalogue*, segment *Toutes* | Built |
| A02 | Segment *Favoris* | Built |
| A16 | Segment *Mes créations* | Not built |
| A14 | Segment *Partagés avec moi* | Not built |

## The page

One page: a search at the top (*Un jeu, une idée, un objectif…*), and under it four segments,
*Toutes*, *Favoris*, *Mes créations* and *Partagés avec moi*, which can also be swiped. The search
and the filters stay at the top while the list scrolls.

A card shows the activity's cover — a plain tile when it has none — the family (*AVENTURE*), the title, and the format, duration and number
of players: *Grand jeu · 90 min · 8–20 joueurs*. A saved activity is marked *ENREGISTRÉ*.

**Only published activities are listed.** An admin also sees the drafts, marked *Brouillon* on
the card and on the sheet. The backend enforces it: a user cannot open a draft even by its link, nor read
its steps, stations, materials or files. A file's own url is not protected.

## Search and filters

- The search looks in the titles.
- Filters drop down from the top (*Filtres ▾*). The most used ones are also quick filters, on one
  line under the search: age, number of children, place.
- A quick filter reads as its name while unset, and as what was chosen once set: a range,
  *Intérieur* or *Extérieur*, or a count of age brackets.
- **Number of children and number of leaders are typed**, a whole number of 1 or more, and
  optional. *Play time* is a step, one at a time: *Courte* (30 min at most), *Moyenne* (31 to 60),
  *Longue* (over 60). Leaders and play time are in the full panel only.
- A filter panel edits a draft. *Appliquer* keeps it; closing the panel drops it.
- *Réinitialiser* clears every filter in the full panel, and only its own filter in a quick
  filter's panel. Like any change there, it needs *Appliquer*.
- **Every filter set must hold, and within one filter any value is enough**: a small game *or* a
  big game.
- **The ages are fixed brackets**: *3–6*, *6–8*, *8–11*, *11–13* and *14–16 ans*, any number of
  them. Brackets that follow one another read as the ages they span (*6–11 ans*), others as a
  count. Neighbours share their bound: 6 is in *3–6* and in *6–8*.
- **Ages keep an activity whose range overlaps any one of the brackets chosen.** A range with no
  upper bound has no limit. Since bounds count, an activity for *8–10 ans* is also under *6–8*.
- **The number of children keeps an activity recommended for that many**: within its bounds, a
  missing one being no limit.
- **The number of leaders keeps an activity needing no more**, one that does not say included.
- **The play time is the sum of the steps', preparing the game aside**
  ([ADR 0044](../adr/0044-an-activity-stores-its-play-time.md)). An activity with none is under
  no step.
- **There is no weather filter.**
- **The place is *Tous*, *Intérieur* or *Extérieur*** — one of the three, *Tous* by default.
  *Intérieur* keeps the activities that can be held inside, *Extérieur* those that can be held
  outside; an activity can be both.
- **The themes are those of the back office**, a workshop's practices among them (*Cuisine*,
  *Musique*…): any number of them, and an activity with any one of them is kept.
- **A filter with two values is *Tous* and the two**, one of the three: the place, and the
  children's pace (*Tous*, *Calme*, *Dynamique*).
- Changing the search or a filter starts the list over. Results that arrive late for the previous
  search are dropped, never mixed in.
- More results load as the list is scrolled.

### The profile

The design pre-fills the filters from the **group** being prepared for: ages, duration,
indoor or outdoor, objectives (UF-08).

What is built uses the **user's own defaults** instead, chosen at the
[onboarding](account.md#onboarding) and in [Mes préférences](account.md#my-preferences): ages
and number of children. A toggle, *Appliquer mon profil*, sits in the filters:

- The profile sets the ages and the number of children only: it holds no place.
- Its number of children is one number.
- Its ages are a range, as the preferences' slider sets them. They set the brackets they share
  more than a bound with — *6–11* sets *6–8* and *8–11*, not *3–6* nor *11–13* — or, for one age,
  every bracket holding it. Ages in no bracket (*17–18*) set none.
- The toggle reads on while the ages and the number of children still match the profile.
- An empty profile is never applied.
- Turning it off clears the ages and the number of children, and nothing else.

## Favourites

- A heart on every card and on the sheet (*Enregistrer*) adds or removes a favourite. A short
  message confirms it; the one for a removal has an undo, which puts the favourite back.
- **Each change is about one activity.** Two hearts tapped quickly one after the other both
  count; neither cancels the other.
- An activity is a favourite once, however many times it is added.
- **An activity unpublished is gone from *Favoris***, for everyone but an admin, once the list is
  back on screen; its link opens nothing. It stays saved, and returns when published again.
- *Favoris* lists them in the order they were added. The design gives it its own search (*Titre
  ou tag…*) and a filter by tag (*Camp*, *Coopération*).

## Mes créations

The user's own sheets: original ones and adaptations of someone else's. Each says what it is:
*Créée par moi · modifiable*, *Brouillon personnel*. Events are not listed here; they stay in the
[planning](planning.md). Creating one is [Creating an activity](activity-authoring.md).

## Partagés avec moi

What a person or the user's structure [shared](sharing.md): *Partagée par Camille · lecture
seule*. Always read-only. Each can be exported as PDF, printed, or its link copied. To adapt one:
*Créer → reprendre une activité existante*, which makes a copy and leaves the source unchanged.

## In context

Opened from the planning to fill a slot or to replace an activity (UF-02, UF-08), the catalogue
keeps the group and the slot. The filters start from the group. Choosing an activity places it in
that slot, and nothing is replaced before the user confirms.

While an activity is [picked for the planning](planning.md#adding-a-block), the catalogue ends with
the picking bar.

## Differs from the design

- **The profile is the user's, not the group's**: groups do not exist yet.
- **The quick filters are age, number of children and place.** The design draws two age ranges
  and *Extérieur*.
- ***Favoris* has no search or tag filter.** The search and the filters belong to *Toutes*.

## Not decided

- **Temps de vie in the catalogue.** A design note says the catalogue holds activities *and*
  temps de vie; the V2 screens show activities only.
- **How the sheet shows "choose for this slot"** when opened in context: no screen draws it.
