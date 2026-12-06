import 'package:ajil/features/planning/models/event.dart';
import 'package:ajil/features/planning/models/preparation.dart';
import 'package:ajil/features/planning/models/scheduled_block.dart';
import 'package:ajil/features/planning/state/preparation.dart';
import 'package:ajil/features/planning/ui/planning_text.dart';
import 'package:ajil/ui/async/async_view.dart';
import 'package:ajil/ui/async/run_action.dart';
import 'package:ajil/ui/i18n/strings.g.dart';
import 'package:ajil/ui/theme/text.dart';
import 'package:ajil/ui/theme/tokens.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';

/// A preparation's checklist, on its edit sheet: *À préparer* and how much of it is done, then
/// the items by activity block, each under its day, time and name — its own material, then each
/// workshop's. Ticking an item saves it. A new preparation has nothing to show yet.
class PreparationChecklistView extends ConsumerWidget {
  const PreparationChecklistView({super.key, required this.preparation});

  /// Null until the preparation is saved.
  final PreparationRef? preparation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.planning.preparation;
    final preparation = this.preparation;
    if (preparation == null) return _Checklist(checklist: null, onToggle: (_) {});

    final provider = preparationChecklistProvider(preparation);
    return AsyncView(
      value: ref.watch(provider),
      onRetry: () => ref.invalidate(provider),
      data: (checklist) => _Checklist(
        checklist: checklist,
        onToggle: (item) => runAction(context, () => ref.read(provider.notifier).toggle(item), failure: t.toggleFailed),
      ),
    );
  }
}

class _Checklist extends StatelessWidget {
  const _Checklist({required this.checklist, required this.onToggle});

  final PreparationChecklist? checklist;
  final ValueChanged<PreparationItem> onToggle;

  @override
  Widget build(BuildContext context) {
    final t = context.t.planning.preparation;
    final groups = checklist?.groups ?? const [];
    final progress = checklist?.progress ?? (done: 0, total: 0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpaces.md,
      children: [
        Row(
          children: [
            Expanded(child: Text(t.title, style: context.headingText)),
            if (progress.total > 0)
              Text(
                t.progress(done: progress.done, total: progress.total),
                style: context.captionText,
              ),
          ],
        ),
        if (groups.isEmpty) Text(t.empty, style: context.captionText),
        for (final group in groups) _Group(group: group, onToggle: onToggle),
      ],
    );
  }
}

/// One activity block's items: its day, time and name, a warning when it starts before the
/// preparation, then its own material, then each workshop's.
class _Group extends StatelessWidget {
  const _Group({required this.group, required this.onToggle});

  final ChecklistGroup group;
  final ValueChanged<PreparationItem> onToggle;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final block = group.block;

    FTileMixin tile(PreparationItem item) => .tile(
      prefix: FCheckbox(value: item.done, onChange: (_) => onToggle(item)),
      title: Text(item.label),
      subtitle: item.quantity.isEmpty ? null : Text(item.quantity),
      onPress: () => onToggle(item),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpaces.sm,
      children: [
        Text(
          t.planning.preparation.blockHeading(
            slot: slotText(t, dayOf(block.start), minuteOfDay(block.start)),
            name: block.label,
          ),
          style: context.bodyText.copyWith(fontWeight: FontWeight.w600),
        ),
        if (group.late)
          Row(
            spacing: AppSpaces.xs,
            children: [
              Icon(FLucideIcons.triangleAlert, size: 14, color: context.theme.colors.destructive),
              Expanded(child: Text(t.planning.preparation.late, style: context.captionText)),
            ],
          ),
        if (group.own.isNotEmpty) FTileGroup(children: [for (final item in group.own) tile(item)]),
        // A workshop's name reads under the activity's, not above it as a tile group's label would.
        for (final workshop in group.workshops) ...[
          Text(t.planning.preparation.workshop(name: workshop.workshop), style: context.captionText),
          FTileGroup(children: [for (final item in workshop.items) tile(item)]),
        ],
      ],
    );
  }
}
