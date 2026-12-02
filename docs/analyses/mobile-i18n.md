# Simplifying the mobile app's wording

**Recommendation:** one CSV per feature holding both languages side by side, the unbuilt screens'
titles in one file, dates formatted by `intl`, and the shared verbs used from `ui`. slang stays.
The change is mechanical: the generated `Translations` API is the same, so no screen changes
except the ones listed in step 3 and 4.

## What makes it hard today

| Problem | Evidence |
|---|---|
| Each string is in two files, far apart | 34 `*.i18n.json` files: `activities_fr` and `activities_en` each 177 lines, same keys, same order. Changing a sentence means opening both and finding the key twice; nothing shows a missing one but `fallback_strategy`, which hides it. |
| Most files hold almost nothing | 10 features (create, follow_up, inventory, notifications, pedagogy ×3, reviews, sharing, structures, tasks, validations, activity_editor) are only `screens` titles for *Bientôt disponible* pages: 20 files for ~25 strings. |
| Dates are rebuilt by hand | `planning.dates` holds 7 weekdays, 12 months and 8 format patterns per language, and `planning/ui/planning_text.dart` assembles them (~100 lines). `intl` is already a dependency and knows French and English dates. |
| The same word is translated many times | *Annuler* ×3, *Valider* ×2, *Enregistrer* ×3, *Conseils* ×3, *Brouillon* ×2, while `ui.actions` already has save/cancel. `activities.filters.age/participants` repeat `ui.range` with a unit. |
| slang syntax leaks into the text | `segments(map)`, `format(map)`… in the keys, and 20 lookups like `t.activities.format[format.name]!` that compile whatever the key is. |
| Names don't match the folders | `activity_editor/i18n/activityEditor_fr.i18n.json`, `follow_up/…/followUp_fr…`: slang wants camelCase namespaces. |

## Proposal

### 1. One CSV per feature, both languages in columns

slang reads a *compact CSV*: the first row names the locales, each next row is a key and its
translations (checked in slang 4.19.2's `translation_map_builder.dart`; the namespace still comes
from the file name).

```csv
key,fr,en
catalogue.title,Catalogue,Catalogue
catalogue.searchHint,"Un jeu, une idée, un objectif…","A game, an idea, a goal…"
format(map).smallGame,Petit jeu,Small game
```

- A translator or the user edits it in any spreadsheet, French and English on the same row.
- A missing translation is an empty cell, visible at a glance.
- `slang.yaml`: `input_file_pattern: .i18n.csv`. Keep the locale in the file name
  (`activities_fr.i18n.csv`) — a CSV without one works today but uses a path slang marks for
  removal in v5.

Cost: commas and quotes are noisier than JSON in a text editor, and nesting becomes dotted keys.
**Alternative** if the files stay edited in VS Code: YAML (`activities_fr.i18n.yaml`) — no quotes,
no braces, comments allowed — but still one file per language. Try both on `activities` before
converting everything.

### 2. One file for the unbuilt screens

Move every `screens` title of a feature that has no screen yet into a single `comingSoon`
namespace (`lib/ui/i18n/comingSoon_fr.i18n.csv`). When a screen is built, its strings move to its
feature. 20 files become 1.

### 3. Dates from `intl`

`DateFormat.MMMMEEEEd(locale)` gives *samedi 21 novembre*, `DateFormat.MMMMd` *21 novembre*,
`DateFormat.yMMMM` *novembre 2026*. Call `initializeDateFormatting()` once in `main.dart`.

- Removes `weekdays`, `months`, `day`, `fullDay`, `withYear` from both languages, and most of
  `planning_text.dart`.
- Keep in the wording only what `intl` does not do: day ranges (*28–29 novembre*) and the French
  clock (*9h30*: `DateFormat("H'h'mm")` in French, `Hm` in English — a choice per locale, kept in
  one function).

### 4. Shared words come from `ui` — done for the verbs

`ui.actions` now holds save / cancel / confirm / add / replace, and `ui.range.any` replaces
`activities.filters.any`. Still to do: *Conseils* is three keys inside `activities`, and the age
and children ranges could be `ui.range` plus a unit (`{range} ans`) instead of four sentences each.

### 5. Typed lookups for enums (optional)

Replace `t.activities.format[format.name]!` by one function per enum next to the screen code
(`formatLabel(t, format)` with a `switch`). The compiler then flags a new enum value with no
label. Costs one switch per enum (about 12); worth it only if enum values change often.

## What stays

- slang, namespaces per feature, `fr` as base and fallback — the wording still carries over to
  another client ([architecture](../architecture.md#changing-the-mobile-apps-technology); update
  that row's "JSON" to "CSV").
- The generated `strings*.g.dart` stay committed.

## Not proposed

- **Dropping English.** It would halve the work, but the language preference exists in the app
  and in the business docs; that is a product decision, not a simplification.
- **ARB / `flutter gen-l10n`.** Flutter's default, but one file per language too, no namespaces,
  no maps or lists.

## Order of work

1. Spike: convert `activities` to CSV (and YAML), run `dart run slang`, compare the diff in
   `strings*.g.dart` — it must be empty.
2. Convert the rest with a script (JSON → compact CSV is a flatten-and-join).
3. Merge the coming-soon titles.
4. Dates through `intl` — has behaviour, so the planning specs (`period_test`, `planning_test`)
   must stay green.
5. Shared words.
