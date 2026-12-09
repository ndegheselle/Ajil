/// forui's theme, built from `brand.dart`: `FTheme(data: appTheme(brightness))`.
library;

import 'package:ajil/ui/theme/brand.dart';
import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

final _light = _build(lightColors);
final _dark = _build(darkColors);
final _rubrics = <(Brightness, Rubric), FThemeData>{};

/// The app's theme, for touch.
FThemeData appTheme(Brightness brightness) => brightness == .dark ? _dark : _light;

/// The theme of a tab's header, drawn on its rubric's colour: text, icons, ghost buttons and the
/// popovers they open take the rubric's colours, so they read on it whatever the brand says.
FThemeData rubricTheme(Rubric rubric, Brightness brightness) =>
    _rubrics.putIfAbsent((brightness, rubric), () => _build(_onRubric(appTheme(brightness).colors, rubric)));

FColors _onRubric(FColors colors, Rubric rubric) {
  final (:background, :foreground) = rubricColors(rubric);

  return colors.copyWith(
    background: background,
    card: background,
    foreground: foreground,
    mutedForeground: foreground.withValues(alpha: 0.75),
    // A ghost button's colours: its press shows as a tint of the text on the rubric.
    secondary: foreground.withValues(alpha: 0.15),
    secondaryForeground: foreground,
    border: foreground.withValues(alpha: 0.2),
  );
}

FThemeData _build(FColors colors) {
  final typography = FTypography(
    display: .inherit(colors: colors, touch: true, fontFamily: AppFonts.display),
    body: .inherit(colors: colors, touch: true, fontFamily: AppFonts.body),
  );
  final style = FStyle.inherit(colors: colors, typography: typography, touch: true).copyWith(
    borderRadius: appRadius,
    focusedOutlineStyle: FFocusedOutlineStyle(color: colors.primary, borderRadius: appRadius.md),
  );

  return FThemeData(colors: colors, typography: typography, style: style, touch: true);
}
