import 'package:ajil/features/planning/models/calendar.dart';
import 'package:ajil/features/planning/models/event.dart';
import 'package:ajil/features/planning/models/scheduled_block.dart';
import 'package:flutter_test/flutter_test.dart';

PlanningEvent event(String id, DateTime start, DateTime end) =>
    PlanningEvent(id: id, owner: 'u1', name: id, start: start, end: end);

ScheduledBlock block(String id, DateTime start, DateTime end) =>
    ScheduledBlock(id: id, user: 'u1', label: id, start: start, end: end);

CalendarView view(CalendarMode mode, DateTime day, {int dayCount = 3}) =>
    CalendarView(mode: mode, day: day, dayCount: dayCount);

void main() {
  group('the days a view lays out', () {
    final saturday = DateTime(2026, 11, 21);

    test('are the day, a few days from it, or its week from Monday', () {
      expect(periodOf(view(CalendarMode.day, saturday)), Period(saturday, DateTime(2026, 11, 22)));
      expect(periodOf(view(CalendarMode.days, saturday, dayCount: 4)), Period(saturday, DateTime(2026, 11, 25)));
      expect(periodOf(view(CalendarMode.week, saturday)), Period(DateTime(2026, 11, 16), DateTime(2026, 11, 23)));
    });

    test("are the whole weeks of a month, the months around's days included", () {
      // November 2026 starts on a Sunday and ends on a Monday.
      final grid = periodOf(view(CalendarMode.month, saturday));

      expect(grid, Period(DateTime(2026, 10, 26), DateTime(2026, 12, 7)));
      expect(daysOf(grid), hasLength(6 * DateTime.daysPerWeek));
    });

    test('count a day as a day across a change of time', () {
      // Clocks go back on the last Sunday of October in Europe.
      final days = daysOf(periodOf(view(CalendarMode.week, DateTime(2026, 10, 21))));

      expect(days.last, DateTime(2026, 10, 25));
      expect(days.every((day) => day.hour == 0), isTrue);
    });
  });

  group('a swipe', () {
    final wednesday = DateTime(2026, 11, 18);

    test('moves by a day, by as many days as shown, or by a week', () {
      expect(shiftedDay(view(CalendarMode.day, wednesday), -1), DateTime(2026, 11, 17));
      expect(shiftedDay(view(CalendarMode.days, wednesday, dayCount: 5), 2), DateTime(2026, 11, 28));
      expect(shiftedDay(view(CalendarMode.week, wednesday), 1), DateTime(2026, 11, 25));
    });

    test("lands on the next month's first day", () {
      expect(shiftedDay(view(CalendarMode.month, DateTime(2026, 12, 31)), 2), DateTime(2027, 2));
    });

    test('leaves the schedule where it is', () {
      expect(shiftedDay(view(CalendarMode.schedule, wednesday), 3), wednesday);
    });
  });

  test("the schedule starts with the rest of the day's month, then lists whole months", () {
    final from = DateTime(2026, 12, 5);

    expect(scheduleMonthOf(from, 0), Period(from, DateTime(2027)));
    expect(scheduleMonthOf(from, 2), Period(DateTime(2027, 2), DateTime(2027, 3)));
  });

  group("a day's agenda", () {
    final days = daysOf(Period(DateTime(2026, 11, 20), DateTime(2026, 11, 23)));

    test('holds an event on every day it takes part of, one ending at midnight ending the day before', () {
      final weekend = event('weekend', DateTime(2026, 11, 20, 18), DateTime(2026, 11, 22));

      final agenda = agendaOf(days, [weekend], const []);

      expect([for (final day in agenda) day.events.length], [1, 1, 0]);
    });

    test('holds a block on the day it starts only, in the order they start', () {
      final late = block('late', DateTime(2026, 11, 21, 14), DateTime(2026, 11, 21, 15));
      final night = block('night', DateTime(2026, 11, 21, 23), DateTime(2026, 11, 22, 1));
      final early = block('early', DateTime(2026, 11, 21, 9), DateTime(2026, 11, 21, 10));

      final agenda = agendaOf(days, const [], [late, night, early]);

      expect([for (final block in agenda[1].blocks) block.id], ['early', 'late', 'night']);
      expect(agenda[2].isEmpty, isTrue);
    });
  });

  test('an event is on one day until it ends past the midnight after', () {
    expect(onOneDay(event('day', DateTime(2026, 11, 21, 9), DateTime(2026, 11, 22))), isTrue);
    expect(onOneDay(event('night', DateTime(2026, 11, 21, 9), DateTime(2026, 11, 22, 10))), isFalse);
  });
}
