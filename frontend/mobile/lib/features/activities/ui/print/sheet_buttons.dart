/// The two ways out of the app for an activity's sheet: on paper, or as a PDF file.
library;

import 'package:ajil/features/activities/models/activity.dart';
import 'package:ajil/features/activities/ui/print/activity_pdf.dart';
import 'package:ajil/ui/async/run_action.dart';
import 'package:ajil/ui/i18n/strings.g.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

/// Opens the system's print dialog, with its preview, on the activity's printed sheet.
class PrintButton extends StatelessWidget {
  const PrintButton({super.key, required this.activity});

  final ActivityData activity;

  @override
  Widget build(BuildContext context) => _SheetButton(
    label: context.t.activities.actions.print,
    icon: FLucideIcons.printer,
    action: () async {
      final document = await _documentOf(context.t, activity);
      await Printing.layoutPdf(
        name: activity.name,
        format: PdfPageFormat.a4,
        // Laid out for A4 whatever the printer proposes.
        dynamicLayout: false,
        onLayout: (_) => document.save(),
      );
    },
  );
}

/// Hands the activity's printed sheet over as a PDF file: a browser downloads it, Android offers
/// where to send or keep it, Windows opens it in the PDF reader.
class DownloadButton extends StatelessWidget {
  const DownloadButton({super.key, required this.activity});

  final ActivityData activity;

  @override
  Widget build(BuildContext context) => _SheetButton(
    label: context.t.activities.actions.download,
    icon: FLucideIcons.download,
    action: () async {
      final document = await _documentOf(context.t, activity);
      final shared = await Printing.sharePdf(bytes: await document.save(), filename: pdfNameOf(activity));
      if (!shared) throw StateError('the PDF could not be handed over');
    },
  );
}

/// An icon button of the sheet's bar, which says when its [action] failed.
class _SheetButton extends StatelessWidget {
  const _SheetButton({required this.label, required this.icon, required this.action});

  final String label;
  final IconData icon;
  final Future<void> Function() action;

  @override
  Widget build(BuildContext context) => FTooltip(
    tipBuilder: (context, _) => Text(label),
    child: FButton.icon(
      variant: .secondary,
      semanticsLabel: label,
      onPress: () => runAction(context, action),
      child: Icon(icon),
    ),
  );
}

Future<pw.Document> _documentOf(Translations t, ActivityData activity) async {
  Future<pw.Font> font(String style) async => pw.Font.ttf(await rootBundle.load('assets/fonts/roboto-$style.ttf'));

  final fonts = pw.ThemeData.withFont(
    base: await font('regular'),
    bold: await font('bold'),
    italic: await font('italic'),
    boldItalic: await font('bolditalic'),
  );
  return activityPdf(t, activity, fonts);
}
