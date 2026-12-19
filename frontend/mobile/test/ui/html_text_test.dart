import 'package:ajil/core/range.dart';
import 'package:ajil/ui/content/html_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('rich text as plain text', () {
    test('starts a line at each block and line break, and drops empty ones', () {
      expect(plainTextOf('<p>Un</p><p></p><p>Deux<br>Trois</p>'), 'Un\nDeux\nTrois');
    });

    test('bullets list items and drops every other tag', () {
      expect(plainTextOf('<ul><li><strong>Foulards</strong></li><li>Ciseaux</li></ul>'), '• Foulards\n• Ciseaux');
    });

    test('decodes the entities the editor writes', () {
      expect(plainTextOf('Jeux&nbsp;calmes &amp; ballons'), 'Jeux calmes & ballons');
    });
  });

  group('rich text in lines of runs', () {
    test('keeps bold, italics and struck text, nested or not', () {
      expect(richLinesOf('<p>Un <strong>jeu <em>calme</em></strong> <s>bruyant</s></p>'), [
        [
          const TextRun('Un '),
          const TextRun('jeu ', bold: true),
          const TextRun('calme', bold: true, italic: true),
          const TextRun(' '),
          const TextRun('bruyant', struck: true),
        ],
      ]);
    });

    test('sets a heading in bold, and ends the style with its tag', () {
      expect(richLinesOf('<h2>But</h2><p>Gagner</p>'), [
        [const TextRun('But', bold: true)],
        [const TextRun('Gagner')],
      ]);
    });

    test('bullets a list item without its style', () {
      expect(richLinesOf('<ul><li><p><strong>Foulards</strong></p></li></ul>'), [
        [const TextRun('• '), const TextRun('Foulards', bold: true)],
      ]);
    });

    test('trims a line across its runs', () {
      expect(richLinesOf('<p> <b>Foulards</b> </p>'), [
        [const TextRun('Foulards', bold: true)],
      ]);
    });

    test('merges runs of one style that a dropped tag split', () {
      expect(richLinesOf('<p>Voir <a href="x">le plan</a></p>'), [
        [const TextRun('Voir le plan')],
      ]);
    });
  });

  group('a range', () {
    const bounds = RangeBounds(floor: 0, ceiling: 18);

    test('reads an end back at its edge as unset', () {
      expect((lowValue(bounds, 0), highValue(bounds, 18)), (null, null));
      expect((lowValue(bounds, 3), highValue(bounds, 12)), (3, 12));
    });

    test('words itself from its ends', () {
      expect(RangeLabel.of(null, null), isA<AnyRange>());
      expect(RangeLabel.of(4, 4), isA<ExactRange>());
      expect(RangeLabel.of(null, 6), isA<UpToRange>());
      expect(RangeLabel.of(3, 6), isA<BetweenRange>());
    });
  });
}
