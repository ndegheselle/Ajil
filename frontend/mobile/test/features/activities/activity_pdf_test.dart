import 'dart:io';

import 'package:ajil/features/activities/models/activity.dart';
import 'package:ajil/features/activities/models/step.dart';
import 'package:ajil/features/activities/ui/print/activity_pdf.dart';
import 'package:ajil/ui/i18n/strings.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/widgets.dart' as pw;

pw.Font _font(String style) =>
    pw.Font.ttf(File('assets/fonts/roboto-$style.ttf').readAsBytesSync().buffer.asByteData());

void main() {
  final t = AppLocale.fr.buildSync();

  group('ageText', () {
    test('says both bounds, one bound or a single age', () {
      expect(ageText(t, const ActivityAudience(ageMin: 8, ageMax: 11)), '8–11 ans');
      expect(ageText(t, const ActivityAudience(ageMin: 8)), '8 ans et +');
      expect(ageText(t, const ActivityAudience(ageMax: 11)), "Jusqu'à 11 ans");
      expect(ageText(t, const ActivityAudience(ageMin: 9, ageMax: 9)), '9 ans');
    });

    test('says nothing when the activity sets no bound', () {
      expect(ageText(t, const ActivityAudience()), isNull);
    });
  });

  test('a long sheet runs over several pages instead of failing to lay out', () async {
    final long = '<p>${'Une consigne à répéter à l’œil nu, sans se presser. ' * 40}</p>';
    final activity = ActivityData(
      id: 'a',
      name: 'La quête du remède',
      safety: [SafetyInstruction(id: 'f', name: 'Feu', description: long)],
      materials: [for (var i = 0; i < 80; i++) ActivityMaterial(id: 'm$i', name: 'Foulard $i', quantity: '1')],
      steps: [
        for (var i = 0; i < 10; i++)
          ActivityStep(
            id: 's$i',
            kind: StepKind.custom,
            title: 'Étape $i',
            description: long,
            actions: const ['Courir'],
          ),
      ],
    );
    final document = activityPdf(
      t,
      activity,
      pw.ThemeData.withFont(
        base: _font('regular'),
        bold: _font('bold'),
        italic: _font('italic'),
        boldItalic: _font('bolditalic'),
      ),
    );

    await document.save();

    expect(document.document.pdfPageList.pages.length, greaterThan(2));
  });
}
