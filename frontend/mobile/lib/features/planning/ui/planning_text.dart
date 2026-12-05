/// How dates, views and events read, in the app's language.
library;

import 'package:ajil/features/planning/models/calendar.dart';
import 'package:ajil/features/planning/models/event.dart';
import 'package:ajil/features/planning/models/scheduled_block.dart';
import 'package:ajil/ui/i18n/strings.g.dart';

String _capitalised(String text) => text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

String _month(Translations t, DateTime day) => t.planning.dates.months[day.month - 1];

String _withYear(Translations t, String date, DateTime day) => t.planning.dates.withYear(date: date, year: day.year);

/// *9h30*, or *10h* on the hour, for a time given in minutes since midnight.
String clockText(Translations t, int minutesOfDay) {
  final hours = minutesOfDay ~/ 60;
  final minutes = minutesOfDay % 60;
  return minutes == 0
      ? t.planning.dates.hour(hours: hours)
      : t.planning.dates.time(hours: hours, minutes: minutes.toString().padLeft(2, '0'));
}

String _clock(Translations t, DateTime moment) => clockText(t, minuteOfDay(moment));

/// *9h30–17h30*.
String _times(Translations t, DateTime start, DateTime end) =>
    t.planning.dates.times(from: _clock(t, start), to: _clock(t, end));

/// *21 novembre*.
String _day(Translations t, DateTime day) => t.planning.dates.day(day: day.day, month: _month(t, day));

/// *Samedi 21 novembre*.
String fullDayText(Translations t, DateTime day) {
  final dates = t.planning.dates;
  return _capitalised(dates.fullDay(weekday: dates.weekdays[day.weekday - 1], day: day.day, month: _month(t, day)));
}

/// *sam.*
String shortWeekday(Translations t, DateTime day) => t.planning.dates.weekdaysShort[day.weekday - 1];

/// *Novembre 2026*.
String monthText(Translations t, DateTime day) =>
    t.planning.dates.monthYear(month: _capitalised(_month(t, day)), year: day.year);

/// *21 novembre*, *28–29 novembre*, *30 novembre – 2 décembre*.
String _days(Translations t, DateTime first, DateTime last) {
  final dates = t.planning.dates;
  if (first == last) return _day(t, first);
  if (first.month == last.month) return dates.dayRange(from: first.day, to: last.day, month: _month(t, last));
  return dates.range(from: _day(t, first), to: _day(t, last));
}

/// The header's title: the month shown — *Décembre* —, or the two a few days span —
/// *Novembre – décembre* —, with the year when it is not [today]'s.
String viewTitle(Translations t, CalendarView view, DateTime today) {
  final period = periodOf(view);
  final spansTwo = switch (view.mode) {
    CalendarMode.days || CalendarMode.week => period.from.month != period.lastDay.month,
    _ => false,
  };
  final first = spansTwo ? period.from : view.day;
  final last = spansTwo ? period.lastDay : view.day;

  final months = spansTwo
      ? t.planning.dates.range(from: _capitalised(_month(t, first)), to: _month(t, last))
      : _capitalised(_month(t, first));
  return first.year == today.year && last.year == today.year ? months : _withYear(t, months, last);
}

/// An event's line under its name: its times on one day, its days otherwise, then its status —
/// *9h30–17h30 · Préparation en cours*, *28–29 novembre*.
String eventSubtitle(Translations t, PlanningEvent event) => [
  onOneDay(event) ? _times(t, event.start, event.end) : _days(t, dayOf(event.start), lastDayOf(event)),
  if (event.status case final status?) t.planning.status[status.name]!,
].join(' · ');

/// A block's time: *9h30–10h15*.
String blockTimes(Translations t, ScheduledBlock block) => _times(t, block.start, block.end);

/// Where a block goes: *Samedi 21 novembre, 10h*.
String slotText(Translations t, DateTime day, int start) =>
    t.planning.dates.at(date: fullDayText(t, day), time: clockText(t, start));
