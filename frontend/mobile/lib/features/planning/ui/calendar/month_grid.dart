import 'package:ajil/features/planning/models/block_runs.dart';
import 'package:ajil/features/planning/models/calendar.dart';
import 'package:ajil/features/planning/models/event.dart';
import 'package:ajil/features/planning/models/scheduled_block.dart';
import 'package:ajil/features/planning/routes.dart';
import 'package:ajil/features/planning/state/block_editor.dart';
import 'package:ajil/features/planning/state/planning.dart';
import 'package:ajil/features/planning/ui/block/block_chip.dart';
import 'package:ajil/features/planning/ui/block/block_sheet.dart';
import 'package:ajil/features/planning/ui/calendar/day_number.dart';
import 'package:ajil/features/planning/ui/planning_text.dart';
import 'package:ajil/ui/async/async_view.dart';
import 'package:ajil/ui/async/run_action.dart';
import 'package:ajil/ui/i18n/strings.g.dart';
import 'package:ajil/ui/theme/text.dart';
import 'package:ajil/ui/theme/tokens.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';

/// A chip's height in a day's cell, and the room the day's number takes above them.
const _chipHeight = 20.0;
const _numberHeight = 30.0;

/// The weeks of [view]'s month, Monday to Sunday, the days of the months around greyed. Each day
/// lists its events, then its blocks, as many as fit before *+2*. A day tapped is shown alone; a
/// block tapped opens its sheet, held it moves to the day it is dropped on, at the same time.
class MonthGrid extends ConsumerWidget {
  const MonthGrid({super.key, required this.view});

  final CalendarView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final period = periodOf(view);
    final items = ref.watch(periodItemsProvider(period));
    final found = items.value;
    if (found == null && items.hasError) {
      return ErrorView(onRetry: () => ref.invalidate(periodItemsProvider(period)));
    }

    final agenda = agendaOf(daysOf(period), found?.events ?? const [], found?.blocks ?? const []);
    final weeks = [
      for (var start = 0; start < agenda.length; start += DateTime.daysPerWeek)
        agenda.sublist(start, start + DateTime.daysPerWeek),
    ];
    final today = ref.watch(todayProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpaces.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              for (final day in weeks.first)
                Expanded(
                  child: Text(shortWeekday(t, day.day), style: context.captionText, textAlign: TextAlign.center),
                ),
            ],
          ),
          for (final week in weeks)
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final day in week)
                    Expanded(
                      child: _DayCell(
                        agenda: day,
                        runs: found?.runs ?? const {},
                        today: today,
                        inMonth: day.day.month == view.day.month,
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// A day of the month: its number, then its events and blocks, as many as fit. A block dropped
/// on it moves to it.
class _DayCell extends ConsumerWidget {
  const _DayCell({required this.agenda, required this.runs, required this.today, required this.inMonth});

  final DayAgenda agenda;
  final Map<String, BlockRuns> runs;
  final DateTime today;
  final bool inMonth;

  Future<void> _moveHere(BuildContext context, WidgetRef ref, ScheduledBlock block) => runAction(
    context,
    () => ref.read(blockEditorProvider).move(block, agenda.day, minuteOfDay(block.start)),
    failure: context.t.planning.block.moveFailed,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.theme.colors;
    final notifier = ref.read(calendarProvider.notifier);
    final chips = [
      for (final event in agenda.events) _EventChip(event: event),
      for (final block in agenda.blocks) _BlockChip(block: block, progress: runs[block.id]?.progress),
    ];

    return DragTarget<ScheduledBlock>(
      onWillAcceptWithDetails: (details) => dayOf(details.data.start) != agenda.day,
      onAcceptWithDetails: (details) => _moveHere(context, ref, details.data),
      builder: (context, candidates, _) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => notifier
          ..select(agenda.day)
          ..show(CalendarMode.day),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: candidates.isEmpty ? null : colors.secondary,
            border: Border(top: BorderSide(color: colors.border)),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final room = ((constraints.maxHeight - _numberHeight) / (_chipHeight + AppSpaces.xxs)).floor();
              final fits = chips.length <= room;
              final shown = fits ? chips : chips.take((room - 1).clamp(0, chips.length));

              return Column(
                spacing: AppSpaces.xxs,
                children: [
                  SizedBox(
                    height: _numberHeight,
                    child: Center(
                      child: DayNumber(day: agenda.day, today: today, muted: !inMonth),
                    ),
                  ),
                  for (final chip in shown) SizedBox(height: _chipHeight, child: chip),
                  if (!fits)
                    Text(
                      context.t.planning.more(n: chips.length - shown.length),
                      style: context.captionText,
                      maxLines: 1,
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _EventChip extends StatelessWidget {
  const _EventChip({required this.event});

  final PlanningEvent event;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => context.push(PlanningRoutes.event(event.id)),
    child: PlanningChip(label: event.name, kind: ChipKind.event),
  );
}

/// A block: a tap opens its sheet; held, it is carried to another day.
class _BlockChip extends StatelessWidget {
  const _BlockChip({required this.block, this.progress});

  final ScheduledBlock block;
  final BlockProgress? progress;

  @override
  Widget build(BuildContext context) {
    final chip = PlanningChip(label: block.label, kind: chipKindOf(block), progress: progress ?? BlockProgress.planned);

    return LayoutBuilder(
      builder: (context, constraints) => LongPressDraggable<ScheduledBlock>(
        data: block,
        feedback: SizedBox(
          width: constraints.maxWidth,
          height: _chipHeight,
          child: PlanningChip(label: block.label, kind: chip.kind, highlighted: true),
        ),
        childWhenDragging: Opacity(opacity: 0.4, child: chip),
        child: GestureDetector(onTap: () => showBlockSheet(context, draftOf(block)), child: chip),
      ),
    );
  }
}
