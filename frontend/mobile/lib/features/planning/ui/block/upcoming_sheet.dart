import 'package:ajil/features/planning/models/event.dart';
import 'package:ajil/features/planning/models/preparation.dart';
import 'package:ajil/features/planning/models/scheduled_block.dart';
import 'package:ajil/features/planning/state/preparation.dart';
import 'package:ajil/features/planning/ui/planning_text.dart';
import 'package:ajil/ui/async/async_view.dart';
import 'package:ajil/ui/async/run_action.dart';
import 'package:ajil/ui/i18n/strings.g.dart';
import 'package:ajil/ui/overlays/sheet.dart';
import 'package:ajil/ui/theme/text.dart';
import 'package:ajil/ui/theme/tokens.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';

/// *Activités à venir*: the activity blocks of the [upcomingDays] after [preparation] starts, by
/// day. Ticking an activity ticks all its material; its chevron shows the lines, to untick some.
/// A line another preparation holds says which. *Enregistrer* links what is ticked and unlinks
/// what no longer is, then closes. Resolves to true once saved.
Future<bool?> showUpcomingSheet(BuildContext context, PreparationRef preparation) => showAppSheet<bool>(
  context,
  title: context.t.planning.preparation.upcoming.title,
  fullHeight: true,
  builder: (_) => _Upcoming(preparation: preparation),
  actionsBuilder: (_) => _SaveButton(preparation: preparation),
);

class _Upcoming extends ConsumerStatefulWidget {
  const _Upcoming({required this.preparation});

  final PreparationRef preparation;

  @override
  ConsumerState<_Upcoming> createState() => _UpcomingState();
}

class _UpcomingState extends ConsumerState<_Upcoming> {
  /// The activity blocks whose lines show.
  final _open = <String>{};

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final strings = t.planning.preparation.upcoming;
    final preparation = widget.preparation;
    final provider = upcomingActivitiesProvider(preparation);
    final selected = ref.watch(upcomingSelectionProvider(preparation));
    final selection = ref.read(upcomingSelectionProvider(preparation).notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpaces.md,
      children: [
        Text(
          strings.window(
            days: upcomingDays,
            date: slotText(t, dayOf(preparation.start), minuteOfDay(preparation.start)),
          ),
          style: context.captionText,
        ),
        AsyncView(
          value: ref.watch(provider),
          onRetry: () => ref.invalidate(provider),
          data: (upcoming) {
            if (upcoming.isEmpty) return Text(strings.none(days: upcomingDays), style: context.bodyText);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpaces.md,
              children: [
                for (final day in upcomingByDay(upcoming))
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSpaces.sm,
                    children: [
                      Text(fullDayText(t, day.day), style: context.labelText),
                      for (final activity in day.activities)
                        _Activity(
                          activity: activity,
                          selected: selected,
                          open: _open.contains(activity.block.id),
                          onToggle: () => selection.toggleActivity(activity),
                          onToggleLine: selection.toggleLine,
                          onOpen: () => setState(() {
                            if (!_open.remove(activity.block.id)) _open.add(activity.block.id);
                          }),
                        ),
                    ],
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// One activity block: a tile with its name, its time, how much of its material is ticked and
/// how much another preparation holds; then, once opened, a tile per line.
class _Activity extends StatelessWidget {
  const _Activity({
    required this.activity,
    required this.selected,
    required this.open,
    required this.onToggle,
    required this.onToggleLine,
    required this.onOpen,
  });

  final UpcomingActivity activity;
  final Set<LineKey> selected;
  final bool open;
  final VoidCallback onToggle;
  final ValueChanged<PreparationItem> onToggleLine;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final strings = t.planning.preparation.upcoming;
    final lines = activity.lines;
    final ticked = activity.selectedIn(selected);
    final elsewhere = activity.heldElsewhere;

    return FTileGroup(
      children: [
        .tile(
          prefix: FCheckbox(
            semanticsLabel: activity.block.label,
            value: lines.isNotEmpty && ticked == lines.length,
            enabled: lines.isNotEmpty,
            onChange: (_) => onToggle(),
          ),
          title: Text(activity.block.label),
          subtitle: _wrapping(
            [
              blockTimes(t, activity.block),
              lines.isEmpty ? strings.noMaterial : strings.selected(selected: ticked, total: lines.length),
              if (elsewhere > 0) strings.elsewhere(n: elsewhere),
            ].join(' · '),
          ),
          suffix: lines.isEmpty
              ? null
              : FButton.icon(
                  variant: .ghost,
                  semanticsLabel: open ? strings.hideLines : strings.showLines,
                  onPress: onOpen,
                  child: Icon(open ? FLucideIcons.chevronUp : FLucideIcons.chevronDown),
                ),
          onPress: lines.isEmpty ? null : onOpen,
        ),
        if (open)
          for (final line in lines)
            .tile(
              prefix: Padding(
                padding: const EdgeInsets.only(left: AppSpaces.lg),
                child: FCheckbox(value: selected.contains(keyOf(line)), onChange: (_) => onToggleLine(line)),
              ),
              title: Text(line.label),
              subtitle: _lineDetails(t, line, activity.elsewhere[keyOf(line)]),
              onPress: () => onToggleLine(line),
            ),
      ],
    );
  }
}

/// A line's quantity, its workshop, and the other preparations holding it; null for none.
Widget? _lineDetails(Translations t, PreparationItem line, List<String>? elsewhere) {
  final strings = t.planning.preparation;
  final details = [
    if (line.quantity.isNotEmpty) line.quantity,
    if (line.workshop.isNotEmpty) strings.workshop(name: line.workshop),
    if (elsewhere != null) strings.upcoming.alsoIn(names: elsewhere.join(', ')),
  ];
  return details.isEmpty ? null : _wrapping(details.join(' · '));
}

/// A tile's subtitle shown whole: the tile cuts it to one line otherwise.
Widget _wrapping(String text) => DefaultTextStyle.merge(overflow: TextOverflow.visible, child: Text(text));

/// *Enregistrer*, enabled once the selection differs from what the preparation holds.
class _SaveButton extends ConsumerWidget {
  const _SaveButton({required this.preparation});

  final PreparationRef preparation;

  Future<void> _save(
    BuildContext context,
    WidgetRef ref,
    List<UpcomingActivity> upcoming,
    Set<LineKey> selected,
  ) async {
    final saved = await runAction(context, () async {
      await ref.read(preparationEditorProvider).link(preparation, upcoming, selected);
      return true;
    }, failure: context.t.planning.preparation.upcoming.saveFailed);
    if (saved == true && context.mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final upcoming = ref.watch(upcomingActivitiesProvider(preparation)).value;
    final selected = ref.watch(upcomingSelectionProvider(preparation));
    final enabled = upcoming != null && changesLinks(upcoming, selected);

    return FButton(
      size: .lg,
      onPress: enabled ? () => _save(context, ref, upcoming, selected) : null,
      child: Text(context.t.planning.preparation.upcoming.save),
    );
  }
}
