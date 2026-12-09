import 'package:ajil/features/planning/models/preparation.dart';
import 'package:ajil/features/planning/models/scheduled_block.dart';
import 'package:ajil/ui/theme/text.dart';
import 'package:ajil/ui/theme/tokens.dart';
import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

/// Below this width, a chip keeps only its label, on a thinner margin.
const _narrowWidth = 48.0;

/// What a chip on the planning stands for: an activity, a time the user named, or an event.
enum ChipKind { activity, named, event }

ChipKind chipKindOf(ScheduledBlock block) => switch (block.kind) {
  BlockKind.activity => ChipKind.activity,
  BlockKind.time => ChipKind.named,
};

/// A block or an event on the planning: its label, and its [time] under it when there is room.
/// An activity is filled in the primary colour, and says where it stands: a list while it is not
/// prepared, a ticked list once it is ready, a play sign once started, a check once done. A named
/// time is drawn on the secondary colour, with a clock; an event is outlined.
class PlanningChip extends StatelessWidget {
  const PlanningChip({
    super.key,
    required this.label,
    required this.kind,
    this.time,
    this.highlighted = false,
    this.status = BlockStatus.notPrepared,
  });

  final String label;
  final ChipKind kind;

  /// Where an activity stands; see [statusOf].
  final BlockStatus status;

  /// *9h30–10h15*; left out where the planning has no room for it.
  final String? time;

  /// Outlined in the foreground colour, while it is moved.
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final (background, foreground) = switch (kind) {
      ChipKind.activity => (colors.primary, colors.primaryForeground),
      ChipKind.named => (colors.secondary, colors.secondaryForeground),
      ChipKind.event => (colors.background, colors.foreground),
    };
    final border = switch ((highlighted, kind)) {
      (true, _) => Border.all(color: colors.foreground, width: 2),
      (false, ChipKind.event) => Border.all(color: colors.primary),
      (false, _) => null,
    };
    final icon = switch ((kind, status)) {
      (ChipKind.named, _) => FLucideIcons.clock,
      (ChipKind.activity, BlockStatus.notPrepared) => FLucideIcons.clipboardList,
      (ChipKind.activity, BlockStatus.ready) => FLucideIcons.clipboardCheck,
      (ChipKind.activity, BlockStatus.started) => FLucideIcons.circlePlay,
      (ChipKind.activity, BlockStatus.finished) => FLucideIcons.circleCheck,
      (ChipKind.event, _) => null,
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
