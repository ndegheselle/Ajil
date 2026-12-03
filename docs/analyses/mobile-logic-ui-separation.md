# Mobile app: logic and UI separation

**Verdict:** ready for a theme change, mostly ready for a restyle. `models/` and `state/` import
neither Flutter nor forui, and `ui/` never calls `api/`. What blocks a clean style swap is a few
planning rules still in a widget, and wording helpers kept inside widget files.

The cost depends on what "a different style" means:

| Change | What it touches |
|---|---|
| Colours, fonts, radius (another forui theme) | `lib/app/app.dart:40`, `lib/ui/theme/` |
| Spacing and layout | about 45 hardcoded sizes in feature `ui/` files, 13 direct `context.theme` reads |
| Another widget kit | 26 of 31 feature `ui/` files plus about 10 files in `lib/ui/` (forui is used directly, ADR 0024) |

## To fix before trying styles

1. **Planning rules in `planning/ui/day_plan/day_plan_page.dart`.** Move them to `models/day_plan.dart`, each with a spec:
   - `_snapMinutes = 5` (line 31) copies `blockStepMinutes` from the model. The drag snaps and clamps
     at lines 316-319. Keep the pixel-to-minute conversion in the widget.
   - `initState` (lines 52-61) decides where the view opens and when to ask for the day's start.
   - The label check (lines 470-472) rejects a blank label but sends it untrimmed. This is a small bug.
2. **Wording helpers live in widget files.** They are plain functions of `Translations` and models,
   so they survive any style, but a rewrite would have to dig them out:
   - `activity_card.dart:13-29`: `participantsText`, `factsOf`. They are also used by the activity page.
   - `activity_card.dart:41`: which "family" a card shows. This is a rule, so it belongs in `models/activity.dart`.
   - `catalogue_filters_sheet.dart:16-38`: `quickRangeText`, `quickFilterText`.
   - `activity_details.dart:37-71`: which detail rows show and their text. Only the tiles are style.
   - "the step's title, or its kind when empty" appears three times: `activity_page.dart:126`,
     `preparation_page.dart:186`, `run_page.dart:77`.
   - `planning/ui/planning_text.dart` and `lib/ui/inputs/range_field.dart:8` are already pure.

   Move them to one file per feature beside `ui/`, for example `features/<name>/text.dart`.
   It may import models and strings, not forui or widgets. Add that rule to `check_architecture.dart`.
3. **Hardcoded values.** The paddings and gaps are `AppSpaces` now, checked by
   `check_architecture.dart`. Left: the numeric sizes (images, pickers), and route the 13
   `context.theme` reads in features through `lib/ui/theme/` or the shared surfaces.
4. **`me_page.dart:18`** hardcodes `['device', 'fr', 'en']`. Build the list from
   `AppLocaleUtils.supportedLocales`, as `app.dart` does.
5. **Enforce the boundary.** `check_architecture.dart` does not reject Flutter or forui imports in
   `state/` and `models/`. None exist today, so the check costs nothing.

## Acceptable as it is

- Ephemeral widget state: show-more toggles, drag offsets, the filters sheet's draft, text controllers.
  The login steps are already a state machine in `state/login_form.dart`.
- Navigation and toasts after a notifier call (save, add, favourite with undo). A new style rewires
  them, but no rule leaks out.
- The catalogue rules are already in models: quick filters, active filter count, profile matching,
  and paging in `LibraryFeed`. There is one entry point for errors and toasts (`runAction`, `AsyncView`).

## Not recommended

An abstract widget-kit interface or wrappers over forui. That is the pass-through layer the standards
reject, and it contradicts ADRs 0004 and 0024. First try the styles as forui themes
(`dart run forui theme create`). If another kit is really needed, rewrite each feature's `ui/` on a
branch. After steps 1-2 that rewrite is markup and wiring only.
