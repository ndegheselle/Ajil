/// An activity's printed sheet: what a leader needs on the field, on A4, in black and white.
library;

import 'package:ajil/features/activities/models/activity.dart';
import 'package:ajil/features/activities/models/preparation.dart';
import 'package:ajil/features/activities/models/step.dart';
import 'package:ajil/ui/content/html_text.dart';
import 'package:ajil/ui/i18n/strings.g.dart';
import 'package:ajil/ui/theme/tokens.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// The most pages a sheet may run to: the package's own limit of 20 is short for a long one.
const _maxPages = 100;

/// "8–11 ans", or nothing when the activity sets no bound.
String? ageText(Translations t, ActivityAudience audience) {
  final age = t.activities.filters.age;
  final min = audience.ageMin;
  final max = audience.ageMax;
  if (min == null && max == null) return null;
  if (max == null) return age.from(min: min!);
  if (min == null) return age.upTo(max: max);
  if (min == max) return age.exactly(min: min);
  return age.between(min: min, max: max);
}

/// The document to print. [fonts] must hold the accents and the ligatures of French, which the
/// PDF's built-in fonts do not.
pw.Document activityPdf(Translations t, ActivityData activity, pw.ThemeData fonts) {
  final preparation = preparationOf(activity);
  final document = pw.Document(title: activity.name, theme: fonts);

  document.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      maxPages: _maxPages,
      footer: (context) => pw.Container(
        alignment: pw.Alignment.centerRight,
        child: pw.Text('${activity.name} · ${context.pageNumber} / ${context.pagesCount}'),
      ),
      build: (_) => [
        pw.Text(activity.name, style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: AppSpaces.sm),
        ..._facts(t, activity),
        if (preparation.safety.isNotEmpty) ..._safety(t, preparation.safety),
        ..._materials(t, preparation),
        if (activity.steps.isNotEmpty) ..._steps(t, activity),
        if (activity.workshops.isNotEmpty) ..._workshops(t, activity.workshops),
      ],
    ),
  );
  return document;
}

List<pw.Widget> _facts(Translations t, ActivityData activity) {
  final fields = t.activities.fields;
  final timing = timingOf(activity);
  final minutes = t.activities.minutes;
  final age = ageText(t, activity.audience);

  return [
    if (age != null) pw.Text('${fields.age} : $age'),
    pw.Text(
      '${fields.totalTime} : ${minutes(minutes: timing.total)} '
      '(${fields.preparationTime.toLowerCase()} : ${minutes(minutes: timing.preparation)}, '
      '${fields.playTime.toLowerCase()} : ${minutes(minutes: timing.play)})',
    ),
  ];
}

/// First after the facts: what must be read before anything else.
List<pw.Widget> _safety(Translations t, List<SafetyInstruction> instructions) => [
  _heading(t.activities.fields.safetyInstructions),
  for (final instruction in instructions) ...[_subheading(instruction.name), ..._rich(instruction.description)],
];

List<pw.Widget> _materials(Translations t, ActivityPreparation preparation) {
  if (preparation.materials.isEmpty && preparation.workshops.isEmpty) return const [];

  return [
    _heading(t.activities.preparation.tabs['materials']!),
    if (preparation.materials.isNotEmpty) _materialTable(t, preparation.materials),
    for (final group in preparation.workshops) ...[
      _subheading(t.activities.preparation.workshop(name: group.workshop)),
      _materialTable(t, group.materials),
    ],
  ];
}

pw.Widget _materialTable(Translations t, List<ActivityMaterial> materials) => pw.TableHelper.fromTextArray(
  headers: [t.activities.preparation.tabs['materials']!, t.activities.sheet.quantity],
  data: [
    for (final material in materials) [material.name, material.quantity],
  ],
  columnWidths: const {0: pw.FlexColumnWidth(2), 1: pw.FlexColumnWidth(1)},
  headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
  cellAlignment: pw.Alignment.centerLeft,
);

List<pw.Widget> _steps(Translations t, ActivityData activity) => [
  _heading(t.activities.sheet.steps),
  for (final (index, step) in activity.steps.indexed) ...[
    _subheading(
      [
        '${index + 1}. ${step.title.isEmpty ? t.activities.stepKind[step.kind.name]! : step.title}',
        if (step.duration > 0) t.activities.minutes(minutes: step.duration),
      ].join(' · '),
    ),
    ..._rich(step.description),
    for (final action in step.actions) pw.Bullet(text: action),
    if (step.stations.isNotEmpty)
      pw.Text(
        '${t.activities.sheet.workshops} : ${stationsOf(step, activity).map((station) => station.name).join(', ')}',
      ),
  ],
];

List<pw.Widget> _workshops(Translations t, List<ActivityWorkshop> workshops) => [
  _heading(t.activities.sheet.workshops),
  for (final workshop in workshops) ...[
    _subheading(
      [
        workshop.name,
        if (workshop.theme.isNotEmpty) workshop.theme,
        if (workshop.adultsRequired > 0) t.activities.sheet.adults(count: workshop.adultsRequired),
      ].join(' · '),
    ),
    ..._rich(workshop.challenges),
  ],
];

/// A section's title over a rule, which black and white keeps.
pw.Widget _heading(String text) => pw.Header(
  level: 1,
  margin: const pw.EdgeInsets.only(top: AppSpaces.lg, bottom: AppSpaces.sm),
  child: pw.Text(text, style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold)),
);

pw.Widget _subheading(String text) => pw.Padding(
  padding: const pw.EdgeInsets.only(top: AppSpaces.sm, bottom: AppSpaces.xxs),
  child: pw.Text(text, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
);

/// The rich text, one widget a line so that a page can break between two of them.
List<pw.Widget> _rich(String html) => [
  for (final line in richLinesOf(html))
    pw.RichText(
      overflow: pw.TextOverflow.span,
      text: pw.TextSpan(
        children: [
          for (final run in line)
            pw.TextSpan(
              text: run.text,
              style: pw.TextStyle(
                fontWeight: run.bold ? pw.FontWeight.bold : null,
                fontStyle: run.italic ? pw.FontStyle.italic : null,
                decoration: run.struck ? pw.TextDecoration.lineThrough : null,
              ),
            ),
        ],
      ),
    ),
];
