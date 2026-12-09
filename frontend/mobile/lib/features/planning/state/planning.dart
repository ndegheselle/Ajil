import 'package:ajil/features/activities/api/activities_api.dart';
import 'package:ajil/features/follow_up/api/history_api.dart';
import 'package:ajil/features/follow_up/state/history.dart';
import 'package:ajil/features/planning/api/events_api.dart';
import 'package:ajil/features/planning/api/preparation_items_api.dart';
import 'package:ajil/features/planning/api/scheduled_blocks_api.dart';
import 'package:ajil/features/planning/models/block_runs.dart';
import 'package:ajil/features/planning/models/calendar.dart';
import 'package:ajil/features/planning/models/event.dart';
import 'package:ajil/features/planning/models/preparation.dart';
import 'package:ajil/features/planning/models/scheduled_block.dart';
import 'package:ajil/features/user/state/session.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Today, at midnight. A provider so a spec can say which day it is.
final todayProvider = Provider<DateTime>((ref) => dayOf(DateTime.now()));

/// The planning's view. It opens on today's week; another mode keeps the day chosen. The calendar
/// says which days it has on screen: see [showing].
class CalendarNotifier extends Notifier<CalendarView> {
  @override
  CalendarView build() => CalendarView(mode: CalendarMode.week, day: ref.read(todayProvider));

  void select(DateTime day) => state = state.copyWith(day: dayOf(day));

  void show(CalendarMode mode) => state = state.copyWith(mode: mode);

  /// The calendar shows [period]: swiped to, or laid out for the mode.
  void shows(Period period) => state = showing(state, period);

  /// Shows [count] days at once, kept between [minDayCount] and [maxDayCount].
  void showDays(int count) =>
      state = state.copyWith(mode: CalendarMode.days, dayCount: count.clamp(minDayCount, maxDayCount));
}

final calendarProvider = NotifierProvider<CalendarNotifier, CalendarView>(CalendarNotifier.new);

/// What a period holds: the user's events taking part of it, their blocks, and where each
/// activity block stands, by block: see [statusOf].
typedef PeriodItems = ({List<PlanningEvent> events, List<ScheduledBlock> blocks, Map<String, BlockStatus> status});

/// The user's events and blocks of [period], and where its activities stand — their runs, and the
/// lines ticked on them against their activities': one read per period shown, so a swipe reads
/// only the period it lands on. Read again once a run is written, or a line ticked.
final periodItemsProvider = FutureProvider.autoDispose.family<PeriodItems, Period>((ref, period) async {
  final user = ref.watch(currentUserIdProvider);
  ref.watch(runsWrittenProvider);
  final (events, blocks) = await (
    ref.read(eventsApiProvider).between(user, period.from, period.until),
    ref.read(scheduledBlocksApiProvider).between(user, period.from, period.until),
  ).wait;
  final planned = blocks.where((block) => block.isActivity).toList();
  final (runs, items, activities) = await (
    ref.read(historyApiProvider).forBlocks(user, [for (final block in planned) block.id]),
    ref.read(preparationItemsApiProvider).forBlocks(user, [for (final block in planned) block.id]),
    ref.read(activitiesApiProvider).byIds([for (final block in planned) block.activityId!]),
  ).wait;
  final byId = {for (final activity in activities) activity.id: activity};
  final progress = blockRunsOf(runs);
  final inPeriod = events.where((event) => overlaps(event, period.from, period.until)).toList();
  return (
    events: inPeriod,
    blocks: blocks,
    status: {
      for (final block in planned)
        block.id: statusOf(
          progress[block.id]?.progress ?? BlockProgress.planned,
          // An activity that cannot be read has nothing to tick: it reads as not prepared.
          ready: switch (byId[block.activityId]) {
            final activity? => checklistOf(activity, blockId: block.id, user: user, items: items).ready,
            null => false,
          },
        ),
    },
  );
});
