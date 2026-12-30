import 'package:ajil/core/range.dart';
import 'package:ajil/features/activities/models/activity.dart';
import 'package:ajil/features/activities/models/quick_mode.dart';
import 'package:ajil/features/activities/ui/_parts/draft_badge.dart';
import 'package:ajil/features/activities/ui/catalogue/catalogue_filters_sheet.dart';
import 'package:ajil/ui/content/surfaces.dart';
import 'package:ajil/ui/i18n/strings.g.dart';
import 'package:ajil/ui/theme/text.dart';
import 'package:ajil/ui/theme/tokens.dart';
import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

/// The short card of a game: its title, ages, duration and material, above its two buttons. It
/// scrolls when it does not fit, the buttons staying put.
class QuickGameCard extends StatelessWidget {
  const QuickGameCard({super.key, required this.activity, required this.onStart, required this.onPass});

  final ActivityData activity;
  final VoidCallback onStart;

  /// Null when no other game is compatible.
  final VoidCallback? onPass;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final (ageMin, ageMax) = (activity.audience.ageMin, activity.audience.ageMax);
    final minutes = timingOf(activity).total;
    final facts = [
      if (ageMin != null || ageMax != null) ageRangeText(t, RangeLabel.of(ageMin, ageMax)),
      if (minutes > 0) t.activities.minutes(minutes: minutes),
    ].join(' · ');
    final materials = materialNamesOf(activity);

    return FCard(
      clipBehavior: Clip.antiAlias,
      style: const .delta(padding: .value(EdgeInsets.zero)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (activity.visualUrl.isEmpty)
                    const ImagePlaceholder(height: 140)
                  else
                    Image.network(
                      activity.visualUrl,
                      height: 140,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const ImagePlaceholder(height: 140),
                    ),
                  Padding(
                    padding: const EdgeInsets.all(AppSpaces.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpaces.sm,
                      children: [
                        if (activity.state == ActivityState.draft) const DraftBadge(),
                        Text(activity.name, style: context.coverText.copyWith(fontSize: context.titleText.fontSize)),
                        if (facts.isNotEmpty) Text(facts, style: context.labelText),
                        if (activity.summary.isNotEmpty) Text(activity.summary, style: context.captionText),
                        Text(t.activities.quick.material.toUpperCase(), style: context.overlineText),
                        if (materials.isEmpty)
                          Text(t.activities.quick.noMaterial, style: context.bodyText)
                        else
                          for (final material in materials) Text('• $material', style: context.bodyText),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpaces.md),
            child: Row(
              spacing: AppSpaces.sm,
              children: [
                Expanded(
                  child: FButton(variant: .outline, size: .lg, onPress: onPass, child: Text(t.activities.quick.pass)),
                ),
                Expanded(
                  child: FButton(size: .lg, onPress: onStart, child: Text(t.activities.quick.start)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
