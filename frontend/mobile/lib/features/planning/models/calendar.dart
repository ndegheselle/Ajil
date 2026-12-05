/// What the planning shows: a view — the coming days, a day, a few days, a week or a month —
/// around the day chosen, and the events and blocks of each of its days.
library;

import 'package:ajil/features/planning/models/event.dart';
import 'package:ajil/features/planning/models/scheduled_block.dart';

/// How the planning shows its days. [schedule] lists what is coming; the others lay days out.
enum CalendarMode { schedule, day, days, week, month }

/// How many days [CalendarMode.days] shows: a choice of the user's, between these two.
const minDayCount = 2;
const maxDayCount = 7;

/// Days in a row, from the midnight of the first to the midnight after the last.
class Period {
  const Period(this.from, this.until);

  final DateTime from;
  final DateTime until;

  /// The last day, at midnight.
  DateTime get lastDay => DateTime(until.year, until.month, until.day - 1);

  @override
  bool operator ==(Object other) => other is Period && other.from == from && other.until == until;

  @override
  int get hashCode => Object.hash(from, until);
}

/// The planning's view: how it shows its days, and the day chosen, which every view holds.
class CalendarView {
  const CalendarView({required this.mode, required this.day, this.dayCount = 3});

  final CalendarMode mode;

  /// A local midnight.
  final DateTime day;

  /// How many days [CalendarMode.days] shows, kept while another mode is shown.
  final int dayCount;

  CalendarView copyWith({CalendarMode? mode, DateTime? day, int? dayCount}) =>
      CalendarView(mode: mode ?? this.mode, day: day ?? this.day, dayCount: dayCount ?? this.dayCount);
}

/// The Monday of [day]'s week.
DateTime weekOf(DateTime day) => DateTime(day.year, day.month, day.day - (day.weekday - DateTime.monday));

/// [day] moved by [count] days. Counted on the calendar, so a day stays a day across a change of time.
DateTime addDays(DateTime day, int count) => DateTime(day.year, day.month, day.day + count);

Period _days(DateTime from, int count) => Period(from, addDays(from, count));

/// The weeks, Monday to Sunday, holding a day of [day]'s month: five or six of them.
Period monthGridOf(DateTime day) {
  final last = DateTime(day.year, day.month + 1, 0);
  return Period(weekOf(DateTime(day.year, day.month)), addDays(weekOf(last), DateTime.daysPerWeek));
}

/// The days [view] lays out: the day chosen, [CalendarView.dayCount] days from it, its week from
/// Monday, or its month's weeks. The schedule is listed by month instead: see [scheduleMonthOf].
Period periodOf(CalendarView view) => switch (view.mode) {
  CalendarMode.day || CalendarMode.schedule => _days(view.day, 1),
  CalendarMode.days => _days(view.day, view.dayCount),
  CalendarMode.week => _days(weekOf(view.day), DateTime.daysPerWeek),
  CalendarMode.month => monthGridOf(view.day),
};

/// The day chosen once [view] is swiped [steps] periods on — back when negative: a day, as many
/// days as it shows, a week, or a month, which lands on the month's first day. The schedule does
/// not swipe: it keeps its day.
DateTime shiftedDay(CalendarView view, int steps) {
  final day = view.day;
  return switch (view.mode) {
    CalendarMode.schedule => day,
    CalendarMode.day => addDays(day, steps),
    CalendarMode.days => addDays(day, steps * view.dayCount),
    CalendarMode.week => addDays(day, steps * DateTime.daysPerWeek),
    CalendarMode.month => DateTime(day.year, day.month + steps),
  };
}

/// The schedule's [index]th month from [from]: the rest of [from]'s month first, then each whole
/// month after it.
Period scheduleMonthOf(DateTime from, int index) {
  if (index == 0) return Period(from, DateTime(from.year, from.month + 1));
  return Period(DateTime(from.year, from.month + index), DateTime(from.year, from.month + index + 1));
}

/// Each day of [period], in order.
List<DateTime> daysOf(Period period) => [
  for (var day = period.from; day.isBefore(period.until); day = addDays(day, 1)) day,
];

/// A day and what it holds.
class DayAgenda {
  const DayAgenda(this.day, {this.events = const [], this.blocks = const []});

  /// A local midnight.
  final DateTime day;

  /// Each in the order they start.
  final List<PlanningEvent> events;
  final List<ScheduledBlock> blocks;

  bool get isEmpty => events.isEmpty && blocks.isEmpty;
}

/// What each of [days] holds: the events taking part of it, one over several days being on each,
/// and the blocks starting on it.
List<DayAgenda> agendaOf(List<DateTime> days, List<PlanningEvent> events, List<ScheduledBlock> blocks) => [
  for (final day in days)
    DayAgenda(
      day,
      events: sortedByStart(events.where((event) => overlaps(event, day, addDays(day, 1)))),
      blocks: [...blocks.where((block) => dayOf(block.start) == day)]..sort((a, b) => a.start.compareTo(b.start)),
    ),
];
