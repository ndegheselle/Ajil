import 'package:ajil/features/planning/models/calendar.dart';
import 'package:ajil/features/planning/state/planning.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// [view]'s periods side by side: a swipe shows the next one, or the one before, and chooses its
/// day — see [shiftedDay]. A day chosen elsewhere — the header, *today*, another mode — starts
/// the pages again from it.
class CalendarPager extends ConsumerStatefulWidget {
  const CalendarPager({super.key, required this.view, required this.pageBuilder});

  final CalendarView view;
  final Widget Function(CalendarView view) pageBuilder;

  @override
  ConsumerState<CalendarPager> createState() => _CalendarPagerState();
}

class _CalendarPagerState extends ConsumerState<CalendarPager> {
  /// The page [_base] is on: far enough from 0 that nobody swipes back to it.
  static const _origin = 100000;

  late CalendarView _base = widget.view;
  var _current = _origin;

  /// Bumped to build a new [PageView], on its first page, when [_base] changes.
  var _generation = 0;
  var _controller = PageController(initialPage: _origin);

  CalendarView _viewAt(int page) => _base.copyWith(day: shiftedDay(_base, page - _origin));

  @override
  void didUpdateWidget(CalendarPager old) {
    super.didUpdateWidget(old);
    final shown = _viewAt(_current);
    final view = widget.view;
    if (view.mode == shown.mode && view.dayCount == shown.dayCount && view.day == shown.day) return;

    final previous = _controller;
    WidgetsBinding.instance.addPostFrameCallback((_) => previous.dispose());
    _base = view;
    _current = _origin;
    _generation++;
    _controller = PageController(initialPage: _origin);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PageView.builder(
    key: ValueKey(_generation),
    controller: _controller,
    onPageChanged: (page) {
      _current = page;
      ref.read(calendarProvider.notifier).select(_viewAt(page).day);
    },
    itemBuilder: (context, page) => widget.pageBuilder(_viewAt(page)),
  );
}
