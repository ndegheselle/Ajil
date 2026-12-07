import 'package:ajil/features/planning/models/block_runs.dart';
import 'package:ajil/features/planning/models/calendar.dart';
import 'package:ajil/features/planning/models/scheduled_block.dart';
import 'package:ajil/features/planning/routes.dart';
import 'package:ajil/features/planning/state/planning.dart';
import 'package:ajil/features/planning/ui/block/block_chip.dart';
import 'package:ajil/features/planning/ui/block/block_sheet.dart';
import 'package:ajil/features/planning/ui/calendar/day_number.dart';
import 'package:ajil/features/planning/ui/planning_text.dart';
import 'package:ajil/ui/async/async_view.dart';
import 'package:ajil/ui/i18n/strings.g.dart';
import 'package:ajil/ui/theme/text.dart';
import 'package:ajil/ui/theme/tokens.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// What is coming from the day chosen, month after month for as long as the user scrolls: each
/// month under its name, and in it each day holding something, its events then its blocks.
class ScheduleList extends ConsumerWidget {
  const ScheduleList({super.key, required this.view});

  final CalendarView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(AppSpaces.page, 0, AppSpaces.page, AppSpaces.xxxl),
      itemBuilder: (context, index) => _ScheduleMonth(period: scheduleMonthOf(view.day, index), today: today),
    );
  }
}

/// A month of the schedule: its name, then its days holding something, or *Rien de prévu.*
class _ScheduleMonth extends ConsumerWidget {
  const _ScheduleMonth({required this.period, required this.today});

  final Period period;
  final DateTime today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: AppSpaces.lg, bottom: AppSpaces.sm),
          child: Text(monthText(t, period.from), style: context.headingText),
        ),
        AsyncView(
          value: ref.watch(periodItemsProvider(period)),
          onRetry: () => ref.invalidate(periodItemsProvider(period)),
          data: (items) {
            final days = agendaOf(daysOf(period), items.events, items.blocks).where((day) => !day.isEmpty).toList();
            if (days.isEmpty) return Text(t.planning.emptyMonth, style: context.captionText);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpaces.md,
              children: [for (final day in days) _ScheduleDay(agenda: day, runs: items.runs, today: today)],
            );
          },
        ),
      ],
    );
  }
}

/// A day of the schedule: its date down the left, its events and blocks beside it, with their times.
class _ScheduleDay extends StatelessWidget {
  const _ScheduleDay({required this.agenda, required this.runs, required this.today});

  final DayAgenda agenda;
  final Map<String, BlockRuns> runs;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final t = context.t;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpaces.sm,
      children: [
        SizedBox(
          width: 44,
          child: DayNumber(day: agenda.day, today: today, weekday: shortWeekday(t, agenda.day)),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpaces.xs,
            children: [
              for (final event in agenda.events)
                GestureDetector(
                  onTap: () => context.push(PlanningRoutes.event(event.id)),
                  child: PlanningChip(label: event.name, kind: ChipKind.event, time: eventSubtitle(t, event)),
                ),
              for (final block in agenda.blocks)
                GestureDetector(
                  onTap: () => showBlockSheet(context, draftOf(block)),
                  child: PlanningChip(
                    label: block.label,
                    kind: chipKindOf(block),
                    progress: runs[block.id]?.progress ?? BlockProgress.planned,
                    time: blockTimes(t, block),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
