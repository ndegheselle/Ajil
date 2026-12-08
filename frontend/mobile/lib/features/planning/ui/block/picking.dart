import 'package:ajil/features/activities/models/activity.dart';
import 'package:ajil/features/planning/models/scheduled_block.dart';
import 'package:ajil/features/planning/routes.dart';
import 'package:ajil/features/planning/state/block_editor.dart';
import 'package:ajil/features/planning/ui/block/block_sheet.dart';
import 'package:ajil/features/planning/ui/planning_text.dart';
import 'package:ajil/ui/i18n/strings.g.dart';
import 'package:ajil/ui/shell/page.dart';
import 'package:ajil/ui/theme/text.dart';
import 'package:ajil/ui/theme/tokens.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';

/// The bar the catalogue and the activity sheets end with while an activity is picked for the
/// planning: *Choisissez une activité*, where it goes, and one icon button. On the catalogue it
/// cancels, back to the planning; on an [activity]'s sheet it picks that activity. Draws nothing
/// outside picking.
class PickingFooter extends ConsumerWidget {
  const PickingFooter({super.key, this.activity});

  final ActivityData? activity;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final draft = ref.watch(pickingProvider);
    if (draft == null) return const SizedBox.shrink();
    final activity = this.activity;

    return BottomActionBar(
      children: [
        Row(
          spacing: AppSpaces.sm,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.planning.picking.title, style: context.labelText),
                  Text(slotText(t, draft.day, draft.start), style: context.captionText, maxLines: 1),
                ],
              ),
            ),
            if (activity == null)
              FTooltip(
                tipBuilder: (context, _) => Text(t.ui.actions.cancel),
                child: FButton.icon(
                  variant: .outline,
                  semanticsLabel: t.ui.actions.cancel,
                  onPress: () {
                    ref.read(pickingProvider.notifier).cancel();
                    context.go(PlanningRoutes.tab);
                  },
                  child: const Icon(FLucideIcons.x),
                ),
              )
            else
              FTooltip(
                tipBuilder: (context, _) => Text(t.planning.picking.choose),
                child: FButton.icon(
                  variant: .primary,
                  semanticsLabel: t.planning.picking.choose,
                  onPress: () => _pick(context, draft, activity),
                  child: const Icon(FLucideIcons.check),
                ),
              ),
          ],
        ),
      ],
    );
  }

  /// Opens the edit sheet with [activity] at the slot being filled; once saved, back to the
  /// planning.
  Future<void> _pick(BuildContext context, BlockDraft slot, ActivityData activity) async {
    final draft = withActivity(
      slot,
      activityId: activity.id,
      name: activity.name,
      playMinutes: timingOf(activity).play,
    );

    final saved = await showBlockSheet(context, draft);
    if (saved == true && context.mounted) context.go(PlanningRoutes.tab);
  }
}
