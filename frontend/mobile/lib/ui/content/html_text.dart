import 'package:ajil/ui/theme/text.dart';
import 'package:flutter/widgets.dart';

const _entities = {'&nbsp;': ' ', '&amp;': '&', '&lt;': '<', '&gt;': '>', '&quot;': '"', '&#39;': "'", '&apos;': "'"};

final _tag = RegExp(r'<(/?)([a-zA-Z][a-zA-Z0-9]*)[^>]*>');

/// Tags that end a line, when they close.
const _blocks = {'p', 'div', 'h1', 'h2', 'h3', 'h4', 'h5', 'h6', 'li', 'ul', 'ol', 'blockquote'};

/// Tags that set text in bold — a heading is a bold line.
const _bold = {'strong', 'b', 'h1', 'h2', 'h3', 'h4', 'h5', 'h6'};
const _italic = {'em', 'i'};
const _struck = {'s', 'strike', 'del'};

/// A stretch of rich text in one style.
class TextRun {
  const TextRun(this.text, {this.bold = false, this.italic = false, this.struck = false});

  final String text;
  final bool bold;
  final bool italic;
  final bool struck;

  bool sameStyle(TextRun other) => other.bold == bold && other.italic == italic && other.struck == struck;

  TextRun withText(String text) => TextRun(text, bold: bold, italic: italic, struck: struck);

  @override
  bool operator ==(Object other) => other is TextRun && other.text == text && sameStyle(other);

  @override
  int get hashCode => Object.hash(text, bold, italic, struck);

  @override
  String toString() => 'TextRun(${[if (bold) 'bold', if (italic) 'italic', if (struck) 'struck'].join(' ')} "$text")';
}

/// The rich text the editor stores, as lines of [TextRun]s: a block or a line break starts a new
/// line, a list item a bullet; bold, italics and struck text keep their style, and every other tag
/// is dropped. Empty lines are dropped, and each line is trimmed. Links show as their text — see
/// "Differs from the design" in the activity sheet's doc.
List<List<TextRun>> richLinesOf(String html) {
  final lines = <List<TextRun>>[[]];
  var bold = 0, italic = 0, struck = 0;

  void add(String text) {
    for (final (index, part) in text.split('\n').indexed) {
      if (index > 0) lines.add([]);
      if (part.isNotEmpty) lines.last.add(TextRun(part, bold: bold > 0, italic: italic > 0, struck: struck > 0));
    }
  }

  int step(int depth, bool closing) => closing ? (depth - 1).clamp(0, depth) : depth + 1;

  var from = 0;
  for (final match in _tag.allMatches(html)) {
    add(_decoded(html.substring(from, match.start)));
    from = match.end;

    final closing = match.group(1)!.isNotEmpty;
    final name = match.group(2)!.toLowerCase();
    if (_bold.contains(name)) bold = step(bold, closing);
    if (_italic.contains(name)) italic = step(italic, closing);
    if (_struck.contains(name)) struck = step(struck, closing);

    if (name == 'br' || (closing && _blocks.contains(name))) {
      lines.add([]);
    } else if (!closing && name == 'li') {
      lines.add([const TextRun('• ')]);
    }
  }
  add(_decoded(html.substring(from)));

  return [
    for (final line in lines)
      if (_trimmed(line) case final runs when runs.isNotEmpty) runs,
  ];
}

/// The rich text's text alone, a line per line of [richLinesOf].
String plainTextOf(String html) =>
    richLinesOf(html).map((line) => line.map((run) => run.text).join()).join('\n');

String _decoded(String text) {
  for (final MapEntry(:key, :value) in _entities.entries) {
    text = text.replaceAll(key, value);
  }
  return text;
}

/// [line] without the spaces at its ends, its neighbours of the same style merged. Empty when it
/// holds only spaces.
List<TextRun> _trimmed(List<TextRun> line) {
  final merged = <TextRun>[];
  for (final run in line) {
    if (merged.isNotEmpty && merged.last.sameStyle(run)) {
      merged.last = merged.last.withText(merged.last.text + run.text);
    } else {
      merged.add(run);
    }
  }

  while (merged.isNotEmpty && merged.first.text.trimLeft().isEmpty) {
    merged.removeAt(0);
  }
  while (merged.isNotEmpty && merged.last.text.trimRight().isEmpty) {
    merged.removeLast();
  }
  if (merged.isEmpty) return merged;

  merged.first = merged.first.withText(merged.first.text.trimLeft());
  merged.last = merged.last.withText(merged.last.text.trimRight());
  return merged;
}

/// Rich text from the editor, as paragraphs and bullets, in bold, italics or struck where it
/// says so. Nothing when it is empty.
class HtmlText extends StatelessWidget {
  const HtmlText(this.html, {super.key, this.style});

  final String html;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final lines = richLinesOf(html);
    if (lines.isEmpty) return const SizedBox.shrink();

    return Text.rich(
      TextSpan(
        children: [
          for (final (index, line) in lines.indexed) ...[
            if (index > 0) const TextSpan(text: '\n'),
            for (final run in line)
              TextSpan(
                text: run.text,
                style: TextStyle(
                  fontWeight: run.bold ? FontWeight.bold : null,
                  fontStyle: run.italic ? FontStyle.italic : null,
                  decoration: run.struck ? TextDecoration.lineThrough : null,
                ),
              ),
          ],
        ],
      ),
      style: style ?? context.bodyText,
    );
  }
}
