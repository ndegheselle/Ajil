import 'dart:math';

import 'package:ajil/ui/theme/brand.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// WCAG's contrast ratio, from 1 (none) to 21 (black on white).
double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();

  return (max(la, lb) + 0.05) / (min(la, lb) + 0.05);
}

// WCAG AA: 4.5 for text, 3 for large text — a tab's title, a button's label.
void main() {
  group('the brand reads', () {
    for (final rubric in Rubric.values) {
      test('on the ${rubric.name} header', () {
        final (:background, :foreground) = rubricColors(rubric);

        expect(contrast(foreground, background), greaterThanOrEqualTo(3));
      });
    }

    for (final (name, colors) in [('light', lightColors), ('dark', darkColors)]) {
      test('as text on the $name page', () {
        expect(contrast(colors.foreground, colors.background), greaterThanOrEqualTo(4.5));
        expect(contrast(colors.mutedForeground, colors.background), greaterThanOrEqualTo(3));
      });

      test('on a main button in $name', () {
        expect(contrast(colors.primaryForeground, colors.primary), greaterThanOrEqualTo(3));
      });
    }
  });
}
