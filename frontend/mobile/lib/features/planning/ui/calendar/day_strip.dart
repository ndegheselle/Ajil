import 'package:ajil/features/planning/state/planning.dart';
import 'package:ajil/features/planning/ui/calendar_dates.dart';
import 'package:ajil/ui/theme/tokens.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';

/// The days around [day] in a line, above the day's hours: a day tapped is shown, and the line
/// follows the day a swipe lands on.
class DayStrip extends ConsumerStatefulWidget {
  const DayStrip({super.key, required this.day});

  final DateTime day;

  @override
  ConsumerState<DayStrip> createState() => _DayStripState();
}

class _DayStripState extends ConsumerState<DayStrip> {
  late final _scroll = FLineCalendarScrollController(
    initialDate: toCalendarDate(widget.day),
    today: toCalendarDate(ref.read(todayProvider)),
  );

  @override
  void didUpdateWidget(DayStrip old) {
    super.didUpdateWidget(old);
    if (old.day != widget.day && _scroll.hasClients) _scroll.animateToDate(toCalendarDate(widget.day));
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const .symmetric(horizontal: AppSpaces.sm),
    child: FLineCalendar(
      control: .lifted(
        date: toCalendarDate(widget.day),
        onChange: (date) {
          if (date != null) ref.read(calendarProvider.notifier).select(fromCalendarDate(date));
        },
      ),
      scrollControl: .managed(controller: _scroll),
    ),
  );
}
