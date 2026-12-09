import 'package:ajil/features/planning/models/calendar.dart';
import 'package:ajil/features/planning/models/event.dart';
import 'package:flutter_test/flutter_test.dart';

PlanningEvent event(String id, DateTime start, DateTime end) =>
    PlanningEvent(id: id, owner: 'u1', name: id, start: start, end: end);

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
    });
  });

  test('the days on screen run from the first midnight to the one at or after the end', () {
    final saturday = DateTime(2026, 11, 21);

    expect(periodOfRange(saturday, DateTime(2026, 11, 23)), Period(saturday, DateTime(2026, 11, 23)));
    expect(periodOfRange(saturday, DateTime(2026, 11, 22, 23, 59)), Period(saturday, DateTime(2026, 11, 23)));
  });

  group('once the calendar shows other days', () {
    final wednesday = DateTime(2026, 11, 18);
    final week = Period(DateTime(2026, 11, 16), DateTime(2026, 11, 23));
    final nextWeek = Period(DateTime(2026, 11, 23), DateTime(2026, 11, 30));

    test('the day chosen stays while it is on screen, else the first shown is chosen', () {
      expect(showing(view(CalendarMode.week, wednesday), week).day, wednesday);
      expect(showing(view(CalendarMode.week, wednesday), nextWeek).day, DateTime(2026, 11, 23));
    });

    test("a month's grid chooses its month's first day, not the days around it", () {
      // December 2026's grid starts on Monday 30 November.
      final december = Period(DateTime(2026, 11, 30), DateTime(2027, 1, 11));

      expect(showing(view(CalendarMode.month, wednesday), december).day, DateTime(2026, 12));
      expect(showing(view(CalendarMode.month, DateTime(2026, 12, 9)), december).day, DateTime(2026, 12, 9));
    });

    test('the view says its title from them, until another mode lays out others', () {
      final shown = showing(view(CalendarMode.days, wednesday), week);

      expect(shown.period, week);
      expect(shown.copyWith(day: DateTime(2026, 11, 20)).period, week);
      expect(shown.copyWith(mode: CalendarMode.day).period, Period(wednesday, DateTime(2026, 11, 19)));
    });
  });

  test('an event is on one day until it ends past the midnight after', () {
    expect(onOneDay(event('day', DateTime(2026, 11, 21, 9), DateTime(2026, 11, 22))), isTrue);
    expect(onOneDay(event('night', DateTime(2026, 11, 21, 9), DateTime(2026, 11, 22, 10))), isFalse);
  });
}
