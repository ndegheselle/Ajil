/// What the planning shows: a view — the coming days, a day, a few days, a week or a month —
/// around the day chosen, and the days the calendar has on screen.
library;

import 'package:ajil/features/planning/models/event.dart';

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

/// The planning's view: how it shows its days, the day chosen, which every view holds, and the
/// days on screen.
class CalendarView {
  const CalendarView({required this.mode, required this.day, this.dayCount = 3, this.shown});

  final CalendarMode mode;

  /// A local midnight.
  final DateTime day;

  /// How many days [CalendarMode.days] shows, kept while another mode is shown.
  final int dayCount;

  /// The days the calendar has on screen, once it said; null until then, and after another mode
  /// is chosen.
  final Period? shown;

  /// The days on screen once the calendar said, else the days [mode] lays out from [day].
  Period get period => shown ?? periodOf(this);

  CalendarView copyWith({CalendarMode? mode, DateTime? day, int? dayCount}) {
    final layout = (mode == null || mode == this.mode) && (dayCount == null || dayCount == this.dayCount);
    return CalendarView(
      mode: mode ?? this.mode,
      day: day ?? this.day,
      dayCount: dayCount ?? this.dayCount,
      // Another layout lays out other days.
      shown: layout ? shown : null,
    );
  }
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
/// Monday, or its month's weeks. The schedule is listed by month: this is its day alone.
Period periodOf(CalendarView view) => switch (view.mode) {
  CalendarMode.day || CalendarMode.schedule => _days(view.day, 1),
  CalendarMode.days => _days(view.day, view.dayCount),
  CalendarMode.week => _days(weekOf(view.day), DateTime.daysPerWeek),
  CalendarMode.month => monthGridOf(view.day),
};

/// Whether [day] is one of [period]'s days.
bool isWithin(Period period, DateTime day) => !day.isBefore(period.from) && day.isBefore(period.until);

/// The days of a range the calendar shows, from [start] to [end]: from [start]'s midnight to the
/// midnight at or after [end], so a range ending at midnight does not take the day after.
Period periodOfRange(DateTime start, DateTime end) {
  final lastMidnight = dayOf(end);
  return Period(dayOf(start), lastMidnight == end ? end : addDays(lastMidnight, 1));
}

/// [view] once the calendar shows [period]: the day chosen stays while it is on screen; otherwise
/// the first day shown is chosen. A month's grid starts in the month before: it shows the month
/// its middle falls in, whose first day is chosen instead.
CalendarView showing(CalendarView view, Period period) {
  final middle = addDays(period.from, DateTime.daysPerWeek * 2);
  final day = switch (view.mode) {
    CalendarMode.month when view.day.year == middle.year && view.day.month == middle.month => view.day,
    CalendarMode.month => DateTime(middle.year, middle.month),
    _ => isWithin(period, view.day) ? view.day : period.from,
  };
  return CalendarView(mode: view.mode, day: day, dayCount: view.dayCount, shown: period);
}
