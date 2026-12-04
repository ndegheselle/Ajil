import 'package:ajil/features/activities/models/activity.dart';
import 'package:ajil/features/activities/models/step.dart';
import 'package:ajil/features/activities/ui/_parts/pager_sheet.dart';
import 'package:ajil/features/activities/ui/_parts/supplies.dart';
import 'package:ajil/ui/content/html_text.dart';
import 'package:ajil/ui/content/surfaces.dart';
import 'package:ajil/ui/i18n/strings.g.dart';
import 'package:ajil/ui/theme/text.dart';
import 'package:ajil/ui/theme/tokens.dart';
import 'package:flutter/widgets.dart';

/// Opens the activity's workshops in a sheet, on the one at [index]: everything each says,
/// its materials included.
Future<void> showWorkshopSheet(BuildContext context, {required List<ActivityWorkshop> workshops, required int index}) =>
    showPagerSheet(
      context,
      title: context.t.activities.sheet.workshops,
      items: workshops,
      index: index,
      itemBuilder: (context, workshop, index) => _Workshop(workshop: workshop, index: index, total: workshops.length),
    );

class _Workshop extends StatelessWidget {
  const _Workshop({required this.workshop, required this.index, required this.total});

  final ActivityWorkshop workshop;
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
              t.sheet.workshopIndex(current: index + 1, total: total).toUpperCase(),
              style: context.overlineText,
            ),
            const Spacer(),
            if (workshop.adultsRequired > 0)
              Text(t.sheet.adults(count: workshop.adultsRequired), style: context.labelText),
          ],
        ),
        Text(workshop.name, style: context.titleText),
        if (workshop.theme.isNotEmpty) Text(workshop.theme, style: context.labelText),
        if (!isBlankHtml(workshop.challenges))
          HtmlText(workshop.challenges, style: context.bodyText.copyWith(fontSize: context.headingText.fontSize)),
        if (workshop.materials.isNotEmpty)
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpaces.md,
              children: [
                Text(t.sheet.workshopMaterials, style: context.labelText),
                Supplies(materials: workshop.materials, resources: const []),
              ],
            ),
          ),
      ],
    );
  }
}
