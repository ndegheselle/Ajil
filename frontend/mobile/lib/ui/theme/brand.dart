/// The app's look: its palette, its fonts, its radii and the colour of each tab. Restyling the app
/// is editing this file — `theme.dart` turns it into forui's theme, and no widget holds a colour
/// value or a font name.
library;

import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

/// Every colour of the design, by what it is. The design's own name is in the comment.
abstract final class Palette {
  /// fond
  static const paper = Color(0xFFFFFFFF);

  /// fond-doux
  static const paperSoft = Color(0xFFF5F1EE);

  /// encre
  static const ink = Color(0xFF0B3D2C);

  /// texte-secondaire
  static const inkMuted = Color(0xFF8C8580);

  /// lien
  static const link = Color(0xFF2F6FD6);

  /// action: the main buttons, the current tab.
  static const action = Color(0xFFEE4B24);

  /// decouvrir
  static const discover = Color(0xFFFFBA52);

  /// creer
  static const create = Color(0xFF1F74DD);

  /// mes-activites
  static const library = Color(0xFF0E7A3C);

  /// menthe
  static const mint = Color(0xFF74E0A9);

  /// marine
  static const navy = Color(0xFF1F3263);

  /// ciel
  static const sky = Color(0xFF3FBCEB);

  /// ambre
  static const amber = Color(0xFFF6A900);

  /// sauge
  static const sage = Color(0xFFD3E3CF);

  // Not in the design: forui needs them.

  /// A hairline on paper.
  static const line = Color(0xFFE9E3DE);

  /// What deletes, kept apart from [action] so a delete never reads as the main button.
  static const danger = Color(0xFFC42B1C);

  /// The dark theme's page, a night blue; its other surfaces are lighter steps of it.
  static const night = Color(0xFF1b292f);
  static const nightCard = Color(0xFF223138);
  static const nightSoft = Color(0xFF293a42);
  static const nightLine = Color(0xFF34464c);
  static const nightMuted = Color(0xFFA7B3C2);
  static const nightDanger = Color(0xFFFF6B5B);
}

/// The font families, declared in `pubspec.yaml`. A family missing there falls back to the
/// platform's font.
abstract final class AppFonts {
  /// Titles: a tab's name, a screen's subject.
  static const display = 'Gabarito';

  /// Everything else.
  static const body = 'Figtree';

  /// An activity's name on its card.
  static const cover = 'Fredoka';
}

/// Very round: a button, a field and a card take [FBorderRadius.md], a tab's sheet
/// [FBorderRadius.xl3].
const appRadius = FBorderRadius(
  xs2: .all(.circular(6)),
  xs: .all(.circular(8)),
  sm: .all(.circular(12)),
  md: .all(.circular(16)),
  lg: .all(.circular(20)),
  xl: .all(.circular(24)),
  xl2: .all(.circular(28)),
  xl3: .all(.circular(32)),
);

final lightColors = FColors(
  brightness: .light,
  systemOverlayStyle: .dark,
  barrier: Palette.ink.withValues(alpha: 0.25),
  background: Palette.paper,
  foreground: Palette.ink,
  primary: Palette.action,
  primaryForeground: Palette.paper,
  secondary: Palette.paperSoft,
  secondaryForeground: Palette.ink,
  muted: Palette.paperSoft,
  mutedForeground: Palette.inkMuted,
  destructive: Palette.danger,
  destructiveForeground: Palette.paper,
  error: Palette.danger,
  errorForeground: Palette.paper,
  card: Palette.paper,
  border: Palette.line,
);

final darkColors = FColors(
  brightness: .dark,
  systemOverlayStyle: .light,
  barrier: const Color(0x99000000),
  background: Palette.night,
  foreground: Palette.paperSoft,
  primary: Palette.action,
  primaryForeground: Palette.paper,
  secondary: Palette.nightSoft,
  secondaryForeground: Palette.paperSoft,
  muted: Palette.nightSoft,
  mutedForeground: Palette.nightMuted,
  destructive: Palette.nightDanger,
  destructiveForeground: Palette.paper,
  error: Palette.nightDanger,
  errorForeground: Palette.paper,
  card: Palette.nightCard,
  border: Palette.nightLine,
);

/// A dock tab: each has its colour, behind its header, so a user always knows where they are.
enum Rubric { discover, planning, create, followUp, pedagogy }

/// A header's colour and the colour of what is written on it. The same in light and dark.
typedef RubricColors = ({Color background, Color foreground});

RubricColors rubricColors(Rubric rubric) => switch (rubric) {
  Rubric.discover => (background: Palette.discover, foreground: Palette.ink),
  Rubric.planning => (background: Palette.sky, foreground: Palette.ink),
  Rubric.create => (background: Palette.create, foreground: Palette.paper),
  Rubric.followUp => (background: Palette.library, foreground: Palette.paper),
  Rubric.pedagogy => (background: Palette.mint, foreground: Palette.ink),
};
