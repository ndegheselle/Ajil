import 'package:ajil/features/activities/models/activity.dart';
import 'package:ajil/features/planning/models/scheduled_block.dart';
import 'package:ajil/features/planning/routes.dart';
import 'package:ajil/features/planning/state/block_editor.dart';
import 'package:ajil/features/planning/state/planning.dart';
import 'package:ajil/features/planning/ui/block/block_sheet.dart';
import 'package:ajil/features/planning/ui/planning_text.dart';
import 'package:ajil/ui/i18n/strings.g.dart';
import 'package:ajil/ui/overlays/toast.dart';
import 'package:ajil/ui/shell/page.dart';
import 'package:ajil/ui/theme/text.dart';
import 'package:ajil/ui/theme/tokens.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';

/// The bar the catalogue and the activity sheets end with while an activity is picked for the
/// planning: *Choisissez une activité*, where it goes, and *Annuler*, which goes back to the
/// planning. Draws nothing otherwise.
class PickingFooter extends ConsumerWidget {
  const PickingFooter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final draft = ref.watch(pickingProvider);
    if (draft == null) return const SizedBox.shrink();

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
            FButton(
              variant: .outline,
              size: .sm,
              mainAxisSize: .min,
              onPress: () {
                ref.read(pickingProvider.notifier).cancel();
                context.go(PlanningRoutes.tab);
              },
              child: Text(t.ui.actions.cancel),
            ),
          ],
        ),
      ],
    );
  }
}

/// *Ajouter au planning*, on an activity's sheet: opens the edit sheet with the activity — at the
/// slot being filled while picking, which then goes back to the planning; otherwise on the
/// planning's day at 9h, and stays on the sheet.
class AddToPlanningButton extends ConsumerWidget {
  const AddToPlanningButton({super.key, required this.activity});

  final ActivityData activity;

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final t = context.t.planning;
    final picking = ref.read(pickingProvider);
    final slot = picking ?? BlockDraft(day: ref.read(calendarProvider).day, start: defaultStartMinutes);
    final draft = withActivity(
      slot,
      activityId: activity.id,
      name: activity.name,
      playMinutes: timingOf(activity).play,
    );

    final saved = await showBlockSheet(context, draft);
    if (saved != true || !context.mounted) return;
    if (picking != null) {
      context.go(PlanningRoutes.tab);
      return;
    }
    showAppToast(context, title: t.block.saved, icon: FLucideIcons.calendarCheck);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.planning.picking;
    final picking = ref.watch(pickingProvider) != null;

    return FTooltip(
      tipBuilder: (context, _) => Text(picking ? t.choose : t.add),
      child: FButton.icon(
        variant: picking ? .primary : .secondary,
        semanticsLabel: picking ? t.choose : t.add,
        onPress: () => _add(context, ref),
        child: Icon(picking ? FLucideIcons.calendarCheck : FLucideIcons.calendarPlus),
      ),
    );
  }
}
