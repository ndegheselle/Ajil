# Running an activity

Two immersive modes, without the tabs. The **guided mode** runs one activity step by step, the
phone in hand. The **quick mode** finds a game right now for the players actually present.

| Screen | | Status |
|---|---|---|
| A07, A15 | A step of the guided mode | Built |
| A09 | *Enregistrer ou quitter*, after the last step | Not built: the app shows a feedback screen instead |
| A08 | *Bilan* of the run | Not built |
| A06 | *Mode rapide* | Built |

## Guided mode

Opened from the sheet's *Mode guidé* (UF-05), or from an activity block of the
[planning](planning.md#a-planned-activitys-state), which the run is then linked to.

- **It runs the steps of the activity, in the author's order, and nothing else.** The general
  preparation and advice stay on the sheet.
- A step shows *ÉTAPE 2 / 5*, its title and what to say, then three tabs: *Consignes*, *Conseils*
  and *Sécurité*. Under them, the leader in charge of this step, the material for this step only,
  and the resources and story useful at this step.
- **A step's actions are a list to tick**, *Actions*, under what to say. Ticking is
  for the leader alone: the ticks are saved nowhere. They outlast moving between steps and
  leaving the run while the app stays open, and *Terminer* clears them, so the next run starts
  with nothing ticked. On the sheet, the same actions are a numbered list to read.
- **A step's stations are listed under it**, *Stations de l'étape*. Tapping one opens it in a
  sheet over the step — its challenges, its material, the adults it needs — so each leader reads
  their own station without leaving the run, and swipes to the step's other stations.
- *Précédent* and *Suivant* move between steps; the last step has *Terminer*.
- Opened at a step that does not exist, it shows the nearest one: the first when none is given,
  the last past the end.
- The phone's back button does what the arrow at the top does.

### Leaving and coming back

From UF-09:

- **Leaving keeps the progress.** A banner, *Activité en cours*, then shows across the app, and
  brings the user back to the same step, with its rules, advice and resources.
- From the banner, the activity is resumed, finished or cancelled.
- ***Annuler* asks for confirmation** before dropping an activity that was started. A cancelled
  activity is not counted.

### Finishing

- *Terminer* asks whether to keep the run (A09). *Enregistrer* adds a **réalisation** to the
  history, on that date and with that group. *Quitter* closes the guided mode without counting
  it.
- Neither removes the activity from the planning.
- The **bilan** is optional (A08): the date and the group; how it went (*Difficile*, *Mitigé*,
  *Positif*); whether the objectives were reached (*Atteints*, *En partie*, *Non atteints*); what
  to remember next time. Saving adds the réalisation with or without the bilan.
- A saved réalisation shows in [Suivi](follow-up.md): in the history, and as a bilan to complete.
- A short game does not call for a full bilan every time.

## Quick mode

Opened by ϟ in the header of any tab, for when a game is needed now (UF-07, A06). Neither the
tabs nor the side menu show.

- It asks how many players are present: *− 12 joueurs +*, the number also typed. This is the
  number actually there, which may differ from the group's usual size. It starts from the number
  of children of the user's [default filters](account.md#onboarding), or 10 when there is none,
  and correcting it does not change the default.
- **It proposes one game at a time, compatible with exactly that number**, as a card on a small
  stack: its title, the ages, the total duration, a sentence and the material (*Sans matériel*).
  Compatible means what the catalogue's number of children means. The order is random.
- *Lancer* opens it in the guided mode; leaving the run comes back to the card. *Passer*, or a
  swipe to the left, proposes another compatible game, starting over after the last one. A swipe
  to the right, or *Précédent*, brings back the one before.
- One number, not a range to set with two handles.
- However many games are skipped, it never switches to the catalogue by itself. An icon at the
  top opens the catalogue for who wants to look further.
- Leaving returns to where the user was.

## Differs from the design

What is built after the last step is a feedback screen, carried over from the earlier web app:
a *well done*, a like, the favourite heart, and a comment.

- **One feedback per user and activity.** The like and the comment end in the same record; a
  later run updates it rather than adding another.
- A second tap while the first is being saved adds nothing.
- The comment is saved without its surrounding spaces, only when it changed, and emptying the
  field removes it.

Also:

- **No réalisation is saved.** Opening the guided mode and finishing it are recorded as a run
  in the [history](follow-up.md#differs-from-the-design) instead.
- **There is no *Activité en cours* banner.** Leaving the run returns to where it was opened: the
  sheet, or the planning.
- **A step's safety** shows as the activity's warning, not as a tab of the step.
- **No leader is named per step**, since there are no events yet.
- **A step shows its picture**, when it has one, above its tabs; *Conseils* holds the advice
  written for this activity, then the tips it links.
