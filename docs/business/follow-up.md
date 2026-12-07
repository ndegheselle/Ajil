# Follow-up

The *Suivi* tab: what the user has to do, the validations, the bilans, and the history of what was
run. Only the history is built, in a simpler form than the design. The design notes that this
tab's detail is still to be worked out.

| Screen | | Status |
|---|---|---|
| C01 | *À faire* | Not built |
| C03 | *Valider l'événement* | Not built |
| C08 | *Demander un ajustement* | Not built |
| C09 | Confirming a whole event's validation | Not built |
| C04 | *Bilans* | Not built |
| C06 | *Bilan pédagogique* | Not built |
| C05 | *Historique* | Built, simpler: see [below](#differs-from-the-design) |
| C07 | *Rapport pédagogique* | Not built |

Three segments: *À faire*, *Bilans*, *Historique*.

## À faire

Everything waiting on the user (C01), in three groups:

- *Mes tâches* — their own [tasks](preparation.md), with the event and the due date;
- *Validations* — *2 validations en attente*, shown only to the people allowed to validate;
- *Bilans à faire* — one per saved [réalisation](running-an-activity.md#finishing).

## Validations

From UF-01 and UF-03:

- **Validation is optional.** A structure's *direction pédagogique* switches it on. Who may
  validate is set per structure and event.
- **Without it**, whoever is allowed adds activities directly, and no status shows.
- **With it**, a request is made for one activity or a whole event, and the people allowed to
  validate are told.
- **Validating covers the objectives, the programme, the organisation, the responsibilities and
  the material. It does not wait for the preparation tasks**, which stay independent.
- The reviewer validates activity by activity, or the whole event (C03).
- ***À ajuster* sends a comment to the creator** (C08), who changes the activity and sends it
  again. The other activities stay validated.
- **There is no *Refusée*.** A request can be withdrawn.
- **Validating a whole event that still has items *À ajuster* asks the reviewer to confirm**
  they checked the changes (C09).
- Each activity's status shows in the [planning](planning.md): *À valider*, *À ajuster*,
  *Validée*.

## Bilans

From UF-11:

- **Three kinds**: a run's bilan (one réalisation), an event's or a day's (a global one at the
  end of the day), and a period's (a term, a half-year, the end of a camp — how often depends on
  the structure).
- The list (C04): *À compléter* or *Terminés*, a search by activity, event or period, and
  *Partager une synthèse*.
- A bilan (C06): participation and how the children felt; the objectives, *Atteints*, *En
  partie* or *Non atteints*; observations and adaptations; points to watch; what to pass on.
- **It tells apart what the children enjoyed and which objectives were reached.**
- **A bilan belongs to its réalisation.** Changing it never adds a second entry to the history.
- What is to be passed on goes to the responsables allowed to read it, in one grouped
  notification.

## History

- The réalisations saved (C05), over six months, one year, two years or a chosen period, for a
  group; how they split by category (*Sport et mouvement · 18*, *Ateliers manuels · 12*…).
- **An entry opens its réalisation and its bilan. There is no *Rejouer*.**
- *Préparer un rapport* leads to the report.

## The report

*Rapport pédagogique* (C07): a period, a group or a [fil conducteur](pedagogy.md), and its
sections:

- the activities run, and how they split by category;
- the objectives, with the team's observations;
- how practice changed: rhythms, durations, diversity;
- the detailed bilans, as far as the user is allowed to see them.

*Prévisualiser*, *Enregistrer*, *Partager*. **The trends are the group's. The report never
measures a child's own progress.**

## Differs from the design

The history lists **runs, not réalisations**, since *Enregistrer* (A09) is not built:

- **A run is recorded when the guided mode opens**, as *Commencée*, and becomes *Terminée* with
  the last step's *Terminer*. A run left halfway stays *Commencée*.
- **A run keeps the step it was left at.** Its entry shows *Étape 3*, and opens the guided mode
  at that step; the steps reached from then on are that run's. A step not saved — the network
  failed — only means the run resumes from an earlier one.
- **Every run is its own entry**: running an activity twice shows it twice.
- **A run started from the planning is linked to its block**, which reads its state from it
  ([planning](planning.md#a-planned-activitys-state)). In the history it is an entry like any
  other.
- *Terminer* with no run started — opened on another device, or its start not saved — adds a
  *Terminée* run on its own.
- Failing to record a run says so, and never stops the run.
- An entry shows the activity, when the run started and its state, the latest first. A finished
  run opens the activity's sheet. A run of an activity the user can no longer read shows *Activité
  indisponible*.

## Not finished

- *À faire* and *Bilans* show *Bientôt disponible*.
- The history has no period, no group and no split by category, and no *Préparer un rapport*.
- Only the latest 200 runs are listed.
