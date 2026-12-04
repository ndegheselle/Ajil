import 'package:ajil/features/activities/models/step.dart';
import 'package:ajil/features/activities/ui/_parts/pager_sheet.dart';
import 'package:ajil/features/activities/ui/_parts/step_content.dart';
import 'package:ajil/ui/i18n/strings.g.dart';
import 'package:ajil/ui/theme/text.dart';
import 'package:ajil/ui/theme/tokens.dart';
import 'package:flutter/widgets.dart';

/// Opens the activity's steps in a sheet, on the one at [index]: everything each says.
Future<void> showStepSheet(BuildContext context, {required List<ActivityStep> steps, required int index}) =>
    showPagerSheet(
      context,
      title: context.t.activities.sheet.steps,
      items: steps,
      index: index,
      itemBuilder: (context, step, index) => _Step(step: step, index: index, total: steps.length),
    );

class _Step extends StatelessWidget {
  const _Step({required this.step, required this.index, required this.total});

  final ActivityStep step;
  final int index;
  final int total;

  @override
  Widget build(BuildContext context) {
    final t = context.t.activities;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpaces.spacing,
      children: [
        Row(
          children: [
            Text(
              t.run.step(current: index + 1, total: total).toUpperCase(),
              style: context.overlineText,
            ),
            const Spacer(),
            if (step.duration > 0) Text(t.minutes(minutes: step.duration), style: context.labelText),
          ],
        ),
        Text(step.title.isEmpty ? t.stepKind[step.kind.name]! : step.title, style: context.titleText),
        StepContent(step: step),
      ],
    );
  }
}
