# Planning

The second tab: the user's events and blocks, shown as a calendar app shows them. An event does
not open yet, and day templates are not built. The earlier web app planned single activities on
dates; events replace that, and it is not carried over.

| Screen | | Status |
|---|---|---|
| B01 | The planning: a calendar of events and blocks | Built, simplified |
| B02 | *Événements* | Not built |
| B03 | *Journées types* | Not built |
| B04 | A day template | Not built |
| B06 | *Créer un événement* | Not built |
| B07 | An event | Not built |
| B08 | *Modifier l'événement* | Not built |
| B09, B10, B11 | Adding a block: an activity, or a temps de vie and its setup | Built on the planning, simplified: a named time, no setup; and a [preparation](#a-preparation) |
| B12, B13 | A block's time, and an overlap | Its time built on the block's page; no overlap check |
| B14 | *Coordination* across units | Not built |
| B16 | *Dupliquer l'événement* | Not built |
| B17, B18 | Saving an event as a day template, editing a template | Not built |

## The planning page

**A header**, then the days, then *+* at the bottom right.

- **The header** reads the month shown — *Décembre*, or *Novembre – décembre* for days across
  two months —, with the year when it is not this one. Tapping it opens a calendar: a day tapped
  is chosen. Beside it, **a menu** picks the view. Then the shell's actions.
- **The calendar is [kalender](https://pub.dev/packages/kalender)'s**, in the app's colours
  ([ADR 0029](../adr/0029-the-planning-calendar-is-kalender.md)).
- **Five views**, in the menu:
  - *Planning*: what is planned, month by month: each day holding something, with its events then
    its blocks and their times. A swipe shows the next month. Today with nothing says *Rien de
    prévu.*
  - *Jour*: the day, headed by its name, then its hours, 0h to 24h, down the left, and its column
    beside them.
  - *N jours*: as many columns. **Between 2 and 7**, set by − and + in the menu; 3 unless changed.
  - *Semaine*: seven columns, Monday to Sunday.
  - *Mois*: the month's weeks, Monday to Sunday, with the days of the months around. Each day
    lists its events, then its blocks, as many as fit, then *+2*, which lists them all. Tapping a
    day shows it alone.
- **The planning opens on today's week.** Another view keeps the day chosen.
- **A swipe** shows the next period — a day, as many days as shown, a week, a month — or the one
  before. The day chosen stays while it is on screen; otherwise the first day shown is chosen — a
  month's first day for a month.
- **The hours open on 8h.** Today's column has a line at the time now.
- **A column's head** is its day — *sam.* over *21*, today's circled — then its events, above the
  hours, each across the days it takes part of. Tapping the day shows it alone; tapping an event
  opens it.
- **A block shows at its time**, as tall as it lasts, half an hour at least so its label stays
  readable; its time under its label when there is room. An activity is filled in the primary
  colour; a named time is drawn on the secondary one, with a clock, and a preparation too, with a
  checklist. **Overlapping blocks share the column**; nothing prevents an overlap. A block
  belongs to the day it starts.
- **A block keeps the label and the length it was saved with**, even if the activity is renamed
  or its steps change afterwards. **Deleting the activity keeps the block**, as a named time.
- **An event is on every day it takes part of.** One ending at midnight ends the day before. In
  *Planning*, it reads its times on one day — *9h30–17h30* —, its days otherwise — *28–29
  novembre* —, then its status.

### Adding a block

- ***+*** adds on the day chosen, at 9h. **Tapping an empty hour** of a column adds on that day,
  at that hour.
- Both ask what to add — *Une activité*, *Un temps* or *Une préparation* —, then open **the new
  block's page**.
  - *Une activité*: the page has *Choisir une activité*, and *Enregistrer* waits for one. It opens
    the catalogue, ending with a bar: *Choisissez une activité*, where the block goes, and a
    cancel button (✕), back to the page as it was left. **One activity is picked**: on its sheet,
    the same bar sits above the actions, its cancel button replaced by a pick button (✓). **Back on
    the block's page**, it shows the activity's name, the day and the time; the user saves it
    there.
  - *Un temps*: a name to type.
  - *Une préparation*: a name to type — *Courses*, *Rassembler le matériel* —, then what it
    [prepares](#a-preparation).

### A block's page

Opened to add a block, or by tapping one on the planning: **full screen, over the dock, a cross
(✕) at the top left** to leave it without saving, and ***Enregistrer* at the top right**. **An
activity's page is titled *Activité*** (*Nouvelle activité* before it is saved), since its name is
on the page; a named time or a preparation is titled by its name once saved.

- **The activity's name**, with *Changer d'activité*, back to the catalogue to pick another, at
  the same place, and *Voir l'activité*. Or, for a named time, **its name**, to type:
  *Enregistrer* waits for it.
- **The date**, on a calendar; **the start**, behind a clock, and **the length**, behind an
  hourglass, on wheels of hours and five minutes. Neither has a label.
- **An activity takes its name and lasts its play time** (the steps after the preparation), as
  they are when it is picked. **One with none lasts 30 minutes**; a named time too, unless changed.
  A length lands on five minutes, five at least.
- **Everything stays within the day.** A block that would run past midnight ends at midnight
  instead.
- *Enregistrer* saves it, closes the page and shows its day; **the calendar goes to a block just
  added**. If saving fails, nothing changes, and the page stays.
- **A saved activity opens in the guided mode** from a button on the page: see
  [below](#a-planned-activitys-state).
- **The bin**, *Retirer*, at the bottom, removes a saved activity or preparation.

### A planned activity's state

**An activity block is *Prévue*, *En cours* or *Terminée*, read from the runs of the guided mode
started from it** ([ADR 0028](../adr/0028-a-planned-activity-is-done-when-a-run-from-it-is.md)):
nothing is stored on the block.

- **Its page opens it in the guided mode**: *Lancer le mode guidé* starts a run linked to the
  block, at the first step. While the latest run is started, *Reprendre à l'étape 3* resumes that
  run where it was left. Once one is finished, the page says *Activité terminée* and *Relancer le
  mode guidé* starts a new run. As from the activity's sheet, failing to record the run says so
  and opens the guided mode anyway.
- **On the planning**, a started activity shows a play sign before its name, and a finished one a
  check, in every view but the narrowest chips.
- **Finished wins**: running a finished activity again leaves it *Terminée*.
- **A run started from the activity's sheet does not count**, even for an activity planned that
  day: only a run started from the block is linked to it.
- **A block given another activity is *Prévue* again**: its runs stay in the history, unlinked.
  Removing the block keeps them too.

### A preparation

A block to buy, gather or print the material of activities planned after it. **Its name says
which**: there is no kind of preparation to choose.

- **Its page** has, under its time, *À préparer* and how much of it is done — *4 / 9* —, then
  its items by activity block, in the order the blocks start: each under its day, time and name —
  *Samedi 12 décembre, 14h · La quête du remède* —, its own material, then each workshop's, under
  *Atelier · Le laboratoire*. Each item reads its name and its quantity. **Ticking one saves it**;
  if saving fails, it is unticked again. A new preparation says *Rien à préparer pour l'instant*.
- **An activity block starting as or before the preparation** keeps its items, and says *Commence
  avant cette préparation*.
- ***Lier des activités*** saves the preparation as it stands, then opens *Activités à venir*: the
  activity blocks of **the 30 days after it starts**, by day. Each says its time, how much of its
  material is ticked — *2 / 5 à préparer* —, and how much another preparation already holds —
  *1 déjà prévu ailleurs*. A block whose activity has no material says *Pas de matériel*, and
  cannot be ticked.
  - **Ticking an activity ticks all its material**, or unticks it all when it all was. Its chevron
    shows its lines, to tick one by one; each says its quantity, its workshop, and the
    preparations holding it — *Aussi dans : Courses*.
  - **What the preparation already holds is ticked to begin with.** *Enregistrer* links what is
    newly ticked and unlinks what no longer is, then goes back to the preparation. It waits for a
    change.
- **The same material can be in several preparations**: bought on Thursday, packed on Friday. It
  is in one preparation once.
- **A line is copied when it is linked**: changing the activity afterwards, or importing it again,
  changes nothing in the checklist. A line the activity no longer lists still shows in *Activités
  à venir*, to unlink.
- **Removing either block removes its items.** An activity block given another activity loses its
  items; one whose activity is deleted keeps them.
- **The bin** removes a saved preparation.
- **Ticking changes no stock.**

### Moving a block

**Holding a block** moves it: in a day's columns, up and down by five minutes and across to
another day; in *Mois*, onto another day. **It keeps its length**, and stays within the day it
lands on. It is saved as soon as it is dropped; if saving fails, it goes back. A block is not
resized on the calendar: its length is set on its page.

### Differs from the design

- **A calendar, not three views.** The wireframes draw *Calendrier*, *Événements* and *Journées
  types* as segments; the app has the calendar alone, until the other two are rebuilt.
- **No group filter.** Groups and structures do not exist yet.
- **No *2 activités à valider* on an event.** Blocks and validations do not exist yet: an event
  shows its status only — *Brouillon*, *Préparation en cours*, *Prêt*.
- **A temps de vie is a name the user types**, not one of the six of B10 (*Accueil*, *Repas*…):
  a day's *Goûter* or *Transition* fit none of them. It has no setup (B11): groups, preparation
  and tasks do not exist yet.
- **A block is saved alone, on a date**: it belongs to no event.
- **Preparation is a block of the planning**, not an event's *Préparation* tab (B15): see
  [preparation](preparation.md#preparation-blocks). It has no responsable and no due date.

## An event

**Creating** (B06, UF-01): a name, the dates (from one day to another), the times, the place,
with or without a night, the group or unit, and the template to start from. **The template's temps
de vie are already in the new event**, and can be changed. Only the people allowed to by their
structure can create one.

**The event** (B07) opens full screen, without the tabs: its name, date and times, place, and
whether there is a night. Three views:

- *Déroulement* — the timeline: each block's time, name, kind (activity or temps de vie),
  duration and status (*À valider*). *+ Ajouter au planning* adds a block;
- *Préparation* — its [tasks](preparation.md);
- *Coordination* — the [units side by side](#coordination).

A group selector, the link to its [fil conducteur](pedagogy.md), and at the bottom *Partager*,
*Modifier*, *Dupliquer*.

**Editing** (B08): *Propriétés* (dates, places, times, nights, groups); the blocks, which can be
reordered by dragging, each with *modifier* — or for an activity *remplacer* or *retirer*;
*+ Ajouter un bloc*; *Enregistrer comme journée type*.

- **Changing a block never changes its source sheet.**
- **A validation stays apart from the preparation.**

**Summary** (UF-10): the event's details lead to its objectives, programme, team, material and
resources, and to a [folder to export or print](sharing.md#a-folder-to-export-or-print-a11-a12). It does
not replace the quick actions on a block.

## Blocks

A block is an activity or a temps de vie, on a date, from a start time, for a duration, for a
group.

**Adding one** (B09): *Une activité* opens the [catalogue in context](catalogue.md#in-context);
*Un temps de vie / libre* opens a list (B10): *Accueil*, *Rassemblement / conseil*, *Repas*,
*Repos / temps libre*, *Services*, *Veillée / nuit*. **The group and the slot chosen are
remembered** through it.

**Setting up a temps de vie** (B11): the date and duration, the group, the organisation, the
preparation, the material, the usual tasks. That setup can be reused in a day template. The
people in charge are chosen in the event's preparation.

**Its time** (B12): the event, the group, the date, the start and the duration. **The end is
computed**: 10:00 for 1 h 30 ends at 11:30. *Vérifier le créneau* checks it.

**An overlap** (B13): when the slot overlaps another block **of the same group**, the app says
which one, and offers the next free slot of the same length, or changing the times. **Nothing
already there is removed or replaced.** Other groups are not checked.

**A block's actions** (UF-02): *Voir*, *Décaler*, *Changer*, *Modifier*, *Matériel*,
*Ressources*, *Retirer*.

## Replacing an activity

From UF-02:

- *Changer* opens the catalogue in context, keeping the slot and the search.
- **Without validation, or for someone allowed to:** the activity is replaced at once.
- **With validation on:** the change becomes a request, following the permissions. **Until it is
  approved, the original activity and its slot stay.**
- A request sent back *À ajuster* comes with a comment; it is changed and sent again.
- The people concerned are told.

## Duplicating

*Dupliquer* (B16) asks for a new start date, then copies:

- the activities and temps de vie, in the same order and with the same durations;
- the groups and the preparation, **with every task back to *À faire***.

**Validations and bilans are not copied.** A whole camp can be duplicated. Duplicating a year's
events at once is planned for later.

## Day templates

A day template is a day's timeline: times, temps de vie, and activity slots either filled or
left *à compléter*. It belongs to Ajil, to a structure, or to one user.

- **Using one** (B04) creates an independent event. **Changing the template afterwards changes no
  event made from it.**
- **Saving an event as a template** (B17): a name; personal or for the structure; whether to keep
  the times and temps de vie, and the preparation and material; whether to keep the activities
  chosen, or leave their slots to fill. **No bilan or validation goes into a template.**
- **Editing a template** (B18) works as editing an event, and changes only that template.

## Coordination

For an event with several units (B14): a grid of times against units, *Ma vue* or *Toutes les
unités*. Each leader can narrow it to their own unit. **It is a view of the event, not another
event.** *Préparation de l'équipe* assigns tasks per group.

## Not finished

- An event (B07) and creating one (B06) open on *Bientôt disponible*; nothing links to B06.
- A block's page opened with no block in memory — a link from outside, or after a restart — says
  an error occurred.
- The view chosen and the number of days are not kept when the app restarts.
- *Événements* (B02) and *Journées types* (B03) were removed with the simple planning page, and
  are to be rebuilt.
- An event's status is set only from the dashboard: nothing in the app changes it yet.
- *Mon planning* in Mon espace does not open the calendar yet.
- **An activity block does not say how much of its material is prepared**, nor which
  preparations hold it: only *Activités à venir* does.
- **No shopping list** groups the same material across the activities of a preparation, though
  each item keeps its catalogue material for it.
- **Material added to an activity after it was linked** is not marked as new in *Activités à
  venir*.
- The window of *Activités à venir* is fixed at 30 days.

## Not decided

- **An *Enregistrer* action on the event.** A design note lists it beside *Partager*,
  *Modifier* and *Dupliquer*; the V2 screen does not draw it.
- **Who sees *Partagés* events.**
- **The calendar's filters.** The first wireframes filtered by structure, group, event and
  person; V2 draws the group only.
