# 0030. The mobile app's look is one brand file, and each tab has its colour

Status: Accepted. Supersedes the palette part of [0024](0024-mobile-app-uses-forui-theme.md);
its icons still hold.

## Context

The mobile app wore forui's neutral theme (ADR 0024): black, white and greys, forui's Inter.
The design now has a direction of its own, *Piste N — Rubriques colorées*: a palette of fourteen
colours, three fonts (Gabarito for titles, Figtree for text, Fredoka for activity names), very
round corners, and a colour per tab, behind its header, with the page on a white sheet over it.

The direction may change again. Restyling should be editing one place, not every screen.

## Decision

**`lib/ui/theme/brand.dart` holds the look**: the palette by what each colour is
(`Palette.ink`, `Palette.action`, with the design's name beside it), the light and dark
`FColors` made from it, the font families, the radii, and each tab's colours
(`rubricColors(Rubric)`). `lib/ui/theme/theme.dart` turns it into forui's `FThemeData`, set in
`lib/app/app.dart`.

The rule of 0024 stays: **a widget reads a colour role** from `context.theme.colors`, a radius
from `context.theme.style.borderRadius`, a text style from `text.dart` — never a value or a
font name.

**A dock tab's page gives `AppPage` its rubric.** Its header is drawn on the rubric's colour,
under a theme whose text, icon and ghost-button colours are the rubric's (`rubricTheme`); its
body sits on a sheet with round top corners. Other screens have no rubric and stay on the page
colour.

**The fonts are files in the app** (`assets/fonts/`, declared in `pubspec.yaml`), one per
weight. Not `google_fonts`: it names a family per weight, so forui's own weights would be faked,
and it fetches the files from Google at run time.

## Consequences

- Restyling is editing `brand.dart`. A colour, font or radius set anywhere else is a bug.
- `test/ui/theme_test.dart` fails when a brand's text no longer reads on its colours: a tab's
  title on its header, text on the page, a main button's label.
- The main buttons and the current tab are `action`, a red. A delete is `Palette.danger`, which
  the design does not have, so a delete never reads as the main button.
- A popover opened from a tab's header (the planning's date and views) takes the rubric's
  colours too.
- forui still has no success, info or warning colour; the palette has the colours for one when
  a screen needs it.
