import 'dart:math';

import 'package:ajil/features/planning/models/block_runs.dart';
import 'package:ajil/features/planning/models/calendar.dart';
import 'package:ajil/features/planning/models/event.dart';
import 'package:ajil/features/planning/ui/calendar/day_number.dart';
import 'package:ajil/features/planning/models/scheduled_block.dart';
import 'package:ajil/features/planning/models/timeline.dart';
import 'package:ajil/features/planning/routes.dart';
import 'package:ajil/features/planning/state/block_editor.dart';
import 'package:ajil/features/planning/state/planning.dart';
import 'package:ajil/features/planning/ui/block/block_chip.dart';
import 'package:ajil/features/planning/ui/block/block_sheet.dart';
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

/// How tall a minute is: an hour is 60 pixels.
const _pixelsPerMinute = 1.0;

/// Room above midnight, so the first line is not cut.
const _top = 8.0;
const _hourColumn = 40.0;

/// How many of a day's events its column heads, before *+2*.
const _shownEvents = 2;

double _offsetOf(int minutes) => _top + minutes * _pixelsPerMinute;

/// Where the hours are scrolled to, kept from one page to the next, so a swipe stays on the same
/// hours. Opens on 8h.
class HourScroll {
  double offset = _offsetOf(8 * 60) - _top;
}

/// The days of [view] side by side — one, a few or a week —, their hours down the left. Each
/// column is headed by its day and its events; its blocks are at their time. A tap on an empty
/// hour adds a block there; a block tapped opens its sheet, held it moves.
class TimeGrid extends ConsumerStatefulWidget {
  const TimeGrid({super.key, required this.view, required this.hourScroll});

  final CalendarView view;
  final HourScroll hourScroll;

  @override
  ConsumerState<TimeGrid> createState() => _TimeGridState();
}

class _TimeGridState extends ConsumerState<TimeGrid> {
  late final _scroll = ScrollController(initialScrollOffset: widget.hourScroll.offset);

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() => widget.hourScroll.offset = _scroll.offset);
    // Adding a block on another day builds the grid of its day afresh.
    WidgetsBinding.instance.addPostFrameCallback((_) => _reveal(ref.read(justAddedProvider)));
  }

  /// Scrolls the hours to [block] when it is on one of these days and out of sight, its start a
  /// quarter down; then forgets it.
  void _reveal(ScheduledBlock? block) {
    if (block == null || !mounted || !_scroll.hasClients) return;
    final period = periodOf(widget.view);
    if (block.start.isBefore(period.from) || !block.start.isBefore(period.until)) return;

    ref.read(justAddedProvider.notifier).shown();
    final start = minuteOfDay(block.start);
    final top = _offsetOf(start);
    final bottom = _offsetOf(start + max(lengthOfBlock(block), defaultActivityMinutes));
    final position = _scroll.position;
    if (top >= position.pixels && bottom <= position.pixels + position.viewportDimension) return;

    final target = (top - position.viewportDimension / 4).clamp(position.minScrollExtent, position.maxScrollExtent);
    _scroll.animateTo(target, duration: const Duration(milliseconds: 300), curve: Curves.easeOutCubic);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final period = periodOf(widget.view);
    final items = ref.watch(periodItemsProvider(period));
    final found = items.value;
    final agenda = agendaOf(daysOf(period), found?.events ?? const [], found?.blocks ?? const []);
    final notifier = ref.read(calendarProvider.notifier);
    ref.listen(justAddedProvider, (_, block) => _reveal(block));

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpaces.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _DayHeaders(
            agenda: agenda,
            today: ref.watch(todayProvider),
            // A day alone has the strip above it to say which.
            showDays: widget.view.mode != CalendarMode.day,
            onDayTap: (day) => notifier
              ..select(day)
              ..show(CalendarMode.day),
          ),
          Expanded(
            child: found == null && items.hasError
                ? ErrorView(onRetry: () => ref.invalidate(periodItemsProvider(period)))
                : SingleChildScrollView(
                    controller: _scroll,
                    child: SizedBox(
                      height: _offsetOf(minutesPerDay) + _top,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const _HourLabels(),
                          Expanded(
                            child: _Columns(
                              agenda: agenda,
                              runs: found?.runs ?? const {},
                              onSlotTap: (day, start) => startAdding(context, ref, day: day, start: start),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// Above each column, its day — *sam.* over *21*, today's circled — when [showDays], and its
/// events. A tap on the day shows it alone.
class _DayHeaders extends StatelessWidget {
  const _DayHeaders({required this.agenda, required this.today, required this.showDays, required this.onDayTap});

  final List<DayAgenda> agenda;
  final DateTime today;
  final bool showDays;
  final ValueChanged<DateTime> onDayTap;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final border = context.theme.colors.border;

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: border)),
      ),
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpaces.xs),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(width: _hourColumn),
            for (final day in agenda)
              Expanded(
                child: Column(
                  spacing: AppSpaces.xxs,
                  children: [
                    if (showDays)
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onDayTap(day.day),
                        child: DayNumber(day: day.day, today: today, weekday: shortWeekday(t, day.day)),
                      ),
                    for (final event in day.events.take(_shownEvents))
                      GestureDetector(
                        onTap: () => context.push(PlanningRoutes.event(event.id)),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpaces.xxs),
                          child: PlanningChip(label: event.name, kind: ChipKind.event),
                        ),
                      ),
                    if (day.events.length > _shownEvents)
                      Text(t.planning.more(n: day.events.length - _shownEvents), style: context.captionText),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The hours of the day, down the left.
class _HourLabels extends StatelessWidget {
  const _HourLabels();

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    const hours = minutesPerDay ~/ 60;

    return SizedBox(
      width: _hourColumn,
      child: Stack(
        children: [
          for (var hour = 1; hour < hours; hour++)
            Positioned(
              top: _offsetOf(hour * 60) - 7,
              left: 0,
              child: Text(clockText(t, hour * 60), style: context.captionText),
            ),
        ],
      ),
    );
  }
}

/// The days' columns: their hours' lines, the time now across today, and each block at its time,
/// side by side with those it overlaps.
class _Columns extends StatelessWidget {
  const _Columns({required this.agenda, required this.runs, required this.onSlotTap});

  final List<DayAgenda> agenda;
  final Map<String, BlockRuns> runs;

  /// An empty hour tapped: its day, and the hour in minutes since midnight.
  final void Function(DateTime day, int start) onSlotTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final now = DateTime.now();
    final todayIndex = agenda.indexWhere((day) => day.day == dayOf(now));
    final days = [for (final day in agenda) day.day];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columnWidth = constraints.maxWidth / agenda.length;

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (details) {
            final position = details.localPosition;
            final index = (position.dx / columnWidth).floor().clamp(0, agenda.length - 1);
            final hour = ((position.dy - _top) / _pixelsPerMinute / 60).floor().clamp(0, 23);
            onSlotTap(days[index], hour * 60);
          },
          child: Stack(
            // A block held is drawn where the finger takes it, over the next columns.
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _GridLines(columns: agenda.length, color: colors.border),
                  ),
                ),
              ),
              if (todayIndex != -1)
                Positioned(
                  top: _offsetOf(minuteOfDay(now)) - 1,
                  left: columnWidth * todayIndex,
                  width: columnWidth,
                  height: 2,
                  child: IgnorePointer(child: ColoredBox(color: colors.primary)),
                ),
              for (final (index, day) in agenda.indexed)
                for (final slot in timelineOf(day.blocks))
                  Positioned(
                    // Keyed so a block keeps its drag while the others move.
                    key: ValueKey(slot.block.id),
                    top: _offsetOf(slot.start),
                    left: columnWidth * index + columnWidth / slot.lanes * slot.lane,
                    width: columnWidth / slot.lanes - 2,
                    height: max(slot.minutes, defaultActivityMinutes) * _pixelsPerMinute - 2,
                    child: _GridBlock(
                      slot: slot,
                      dayIndex: index,
                      days: days,
                      columnWidth: columnWidth,
                      progress: runs[slot.block.id]?.progress ?? BlockProgress.planned,
                    ),
                  ),
            ],
          ),
        );
      },
    );
  }
}

/// A line at each hour, and one between each two days.
class _GridLines extends CustomPainter {
  const _GridLines({required this.columns, required this.color});

  final int columns;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (var hour = 0; hour <= minutesPerDay ~/ 60; hour++) {
      final y = _offsetOf(hour * 60);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
    for (var column = 0; column <= columns; column++) {
      final x = size.width / columns * column;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(_GridLines old) => old.columns != columns || old.color != color;
}

/// A block on its column: its label, and its time when it is tall enough. A tap opens its sheet.
/// Held, it follows the finger: up and down by five minutes, across to another day; dropped, it
/// stays where it landed while it is saved.
class _GridBlock extends ConsumerStatefulWidget {
  const _GridBlock({
    required this.slot,
    required this.dayIndex,
    required this.days,
    required this.columnWidth,
    required this.progress,
  });

  final TimelineSlot slot;
  final BlockProgress progress;
  final int dayIndex;
  final List<DateTime> days;
  final double columnWidth;

  @override
  ConsumerState<_GridBlock> createState() => _GridBlockState();
}

typedef _Place = ({int dayIndex, int start});

class _GridBlockState extends ConsumerState<_GridBlock> {
  var _drag = Offset.zero;
  var _dragging = false;

  /// Where the block was dropped, until it is read back from there.
  _Place? _landed;

  _Place get _dragged {
    final dayIndex = (widget.dayIndex + (_drag.dx / widget.columnWidth).round()).clamp(0, widget.days.length - 1);
    final moved = (_drag.dy / _pixelsPerMinute / blockStepMinutes).round() * blockStepMinutes;
    return (dayIndex: dayIndex, start: clampStart(widget.slot.start + moved, widget.slot.minutes));
  }

  @override
  void didUpdateWidget(_GridBlock old) {
    super.didUpdateWidget(old);
    if (old.slot.block.start != widget.slot.block.start) _landed = null;
  }

  Future<void> _drop() async {
    final place = _dragged;
    setState(() {
      _dragging = false;
      _drag = Offset.zero;
    });
    if (place.dayIndex == widget.dayIndex && place.start == widget.slot.start) return;

    setState(() => _landed = place);
    final block = widget.slot.block;
    final moved = await runAction(context, () async {
      await ref.read(blockEditorProvider).move(block, widget.days[place.dayIndex], place.start);
      return true;
    }, failure: context.t.planning.block.moveFailed);
    if (moved != true && mounted) setState(() => _landed = null);
  }

  @override
  Widget build(BuildContext context) {
    final block = widget.slot.block;
    final place = _dragging ? _dragged : _landed;
    final shown = place == null ? block : movedTo(block, widget.days[place.dayIndex], place.start);
    final offset = switch ((_dragging, _landed)) {
      (true, _) => _drag,
      (false, final landed?) => Offset(
        (landed.dayIndex - widget.dayIndex) * widget.columnWidth,
        (landed.start - widget.slot.start) * _pixelsPerMinute,
      ),
      _ => Offset.zero,
    };
    final tall = max(widget.slot.minutes, defaultActivityMinutes) * _pixelsPerMinute >= 40;

    return Transform.translate(
      offset: offset,
      child: GestureDetector(
        onTap: () => showBlockSheet(context, draftOf(block)),
        onLongPressStart: (_) => setState(() => _dragging = true),
        onLongPressMoveUpdate: (details) => setState(() => _drag = details.offsetFromOrigin),
        onLongPressEnd: (_) => _drop(),
        child: PlanningChip(
          // Moved, a short block shows where it lands rather than its label.
          label: _dragging && !tall ? blockTimes(context.t, shown) : block.label,
          kind: chipKindOf(block),
          progress: widget.progress,
          time: tall ? blockTimes(context.t, shown) : null,
          highlighted: _dragging,
        ),
      ),
    );
  }
}
