import 'package:ajil/features/planning/models/block_runs.dart';
import 'package:ajil/features/planning/models/scheduled_block.dart';
import 'package:ajil/ui/theme/text.dart';
import 'package:ajil/ui/theme/tokens.dart';
import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

/// Below this width, a chip keeps only its label, on a thinner margin.
const _narrowWidth = 48.0;

/// What a chip on the planning stands for: an activity, a time the user named, a preparation, or
/// an event.
enum ChipKind { activity, named, preparation, event }

ChipKind chipKindOf(ScheduledBlock block) => switch (block.kind) {
  BlockKind.activity => ChipKind.activity,
  BlockKind.time => ChipKind.named,
  BlockKind.preparation => ChipKind.preparation,
};

/// A block or an event on the planning: its label, and its [time] under it when there is room.
/// An activity is filled in the primary colour; a named time is drawn on the secondary one, with
/// a clock, and a preparation too, with a checklist; an event is outlined. An activity started
/// from the planning shows a play sign, and one done a check.
class PlanningChip extends StatelessWidget {
  const PlanningChip({
    super.key,
    required this.label,
    required this.kind,
    this.time,
    this.highlighted = false,
    this.progress = BlockProgress.planned,
  });

  final String label;
  final ChipKind kind;

  /// Where an activity stands; see [blockRunsOf].
  final BlockProgress progress;

  /// *9h30–10h15*; left out where the planning has no room for it.
  final String? time;

  /// Outlined in the foreground colour, while it is moved.
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final (background, foreground) = switch (kind) {
      ChipKind.activity => (colors.primary, colors.primaryForeground),
      ChipKind.named || ChipKind.preparation => (colors.secondary, colors.secondaryForeground),
      ChipKind.event => (colors.background, colors.foreground),
    };
    final border = switch ((highlighted, kind)) {
      (true, _) => Border.all(color: colors.foreground, width: 2),
      (false, ChipKind.event) => Border.all(color: colors.primary),
      (false, _) => null,
    };
    final icon = switch ((kind, progress)) {
      (ChipKind.named, _) => FLucideIcons.clock,
      (ChipKind.preparation, _) => FLucideIcons.listChecks,
      (ChipKind.activity, BlockProgress.finished) => FLucideIcons.circleCheck,
      (ChipKind.activity, BlockProgress.started) => FLucideIcons.circlePlay,
      (ChipKind.activity, BlockProgress.planned) || (ChipKind.event, _) => null,
    };
    // In a narrow column, the icon would leave no room for the label.
    Widget title(bool narrow) => Row(
      spacing: AppSpaces.xxs,
      children: [
        if (icon != null && !narrow) Icon(icon, size: 12, color: foreground),
        Expanded(
          child: Text(
            label,
            style: context.labelText.copyWith(color: foreground),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );

    return DecoratedBox(
      decoration: BoxDecoration(color: background, border: border, borderRadius: context.theme.style.borderRadius.sm),
      child: ClipRect(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final narrow = constraints.maxWidth < _narrowWidth;
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: narrow ? AppSpaces.xs : AppSpaces.xs, vertical: AppSpaces.xs),
              child: switch (time) {
                null => title(narrow),
                final time => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    title(narrow),
                    Text(
                      time,
                      style: context.captionText.copyWith(color: foreground),
                      maxLines: 1,
                      overflow: TextOverflow.clip,
                    ),
                  ],
                ),
              },
            );
          },
        ),
      ),
    );
  }
}
