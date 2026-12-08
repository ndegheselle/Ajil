import 'dart:async';

import 'package:ajil/features/planning/models/block_runs.dart';
import 'package:ajil/features/planning/models/calendar.dart';
import 'package:ajil/features/planning/models/event.dart';
import 'package:ajil/features/planning/models/scheduled_block.dart';
import 'package:ajil/features/planning/routes.dart';
import 'package:ajil/features/planning/state/block_editor.dart';
import 'package:ajil/features/planning/state/planning.dart';
import 'package:ajil/features/planning/ui/block/block_chip.dart';
import 'package:ajil/features/planning/ui/block/block_page.dart';
import 'package:ajil/features/planning/ui/planning_text.dart';
import 'package:ajil/ui/async/async_view.dart';
import 'package:ajil/ui/async/run_action.dart';
import 'package:ajil/ui/i18n/strings.g.dart';
import 'package:ajil/ui/theme/text.dart';
import 'package:ajil/ui/theme/tokens.dart';
// kalender draws on Material's widgets, and reads its theme there.
// ignore: deprecated_member_use
import 'package:flutter/material.dart' show ColorScheme, Material, MaterialType, Theme, ThemeData;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:kalender/kalender.dart';

/// How tall a minute is: an hour is 60 pixels.
const _heightPerMinute = 1.0;

/// The hours open on 8h.
const _openingTime = KalenderTime(hour: 8, minute: 0);

/// Below this height, a block shows its label alone.
const _tallTile = 40.0;

/// The planning's days, drawn by kalender: the view [calendarProvider] holds — what is coming, a
/// day, a few days, a week or a month —, the events and blocks of the days on screen, read as a
/// swipe shows them. A tap on an empty hour adds a block there; a block tapped opens its page,
/// held it moves; an event tapped opens it; a day's name shows it alone.
class PlanningCalendar extends ConsumerStatefulWidget {
  const PlanningCalendar({super.key});

  @override
  ConsumerState<PlanningCalendar> createState() => _PlanningCalendarState();
}

class _PlanningCalendarState extends ConsumerState<PlanningCalendar> {
  late final _kalender = KalenderController(viewConfiguration: _configurationOf(ref.read(calendarProvider)));
  final _events = DefaultEventsController();

  /// The days whose events and blocks the calendar holds, and the read that fills it.
  Period? _period;
  ProviderSubscription<AsyncValue<PeriodItems>>? _items;
  var _failed = false;

  @override
  void initState() {
    super.initState();
    _kalender.visibleDateTimeRange.addListener(_onVisible);
    _onVisible();
  }

  @override
  void dispose() {
    _kalender.visibleDateTimeRange.removeListener(_onVisible);
    _items?.close();
    _kalender.dispose();
    _events.dispose();
    super.dispose();
  }

  /// The days on screen changed: says so to the planning, which reads their title and keeps its
  /// day among them, and reads what they hold. Out of the frame, which may be building.
  void _onVisible() {
    final range = _kalender.visibleDateTimeRange.value;
    final period = periodOfRange(range.start, range.end);
    scheduleMicrotask(() {
      if (!mounted) return;
      ref.read(calendarProvider.notifier).shows(period);
      _read(period);
    });
  }

  void _read(Period period) {
    if (period == _period) return;
    _period = period;
    _items?.close();
    _items = ref.listenManual(periodItemsProvider(period), (_, items) => _fill(items), fireImmediately: true);
  }

  /// Fills the calendar with [items] once read; while they are read again, it keeps what it had.
  void _fill(AsyncValue<PeriodItems> items) {
    final failed = items.hasError && !items.hasValue;
    if (failed != _failed) setState(() => _failed = failed);
    final found = items.value;
    if (found == null) return;

    _events.replaceEvents([
      for (final event in found.events)
        if (event.end.isAfter(event.start)) _Item.event(event),
      for (final block in found.blocks)
        if (block.end.isAfter(block.start))
          _Item.block(block, progress: found.runs[block.id]?.progress ?? BlockProgress.planned),
    ]);
  }

  /// Follows the planning's view: another mode lays the days out again, on the day chosen; a day
  /// chosen off screen — from the header, or a block saved — is shown.
  void _follow(CalendarView? previous, CalendarView view) {
    if (previous?.mode != view.mode || previous?.dayCount != view.dayCount) {
      _kalender.viewConfiguration = _configurationOf(view);
      return;
    }
    if (view.shown case final shown? when !isWithin(shown, view.day)) _kalender.jumpToDate(view.day);
  }

  /// A block just saved: the calendar goes to its time.
  void _reveal(ScheduledBlock? block) {
    if (block == null) return;
    ref.read(justAddedProvider.notifier).shown();
    if (ref.read(calendarProvider).mode case CalendarMode.month || CalendarMode.schedule) return;
    _kalender.animateToDateTime(block.start);
  }

  void _onTap(KalenderEvent tapped) {
    switch (tapped) {
      case _Item(:final block?):
        openBlock(context, ref, draftOf(block));
      case _Item(:final event?):
        context.push(PlanningRoutes.event(event.id));
    }
  }

  /// An empty hour tapped adds a block there; a month's day tapped shows it alone.
  void _onEmptyTap(DateTime moment) {
    final view = ref.read(calendarProvider);
    switch (view.mode) {
      case CalendarMode.month:
        _showDay(moment);
      case CalendarMode.schedule:
        break;
      default:
        startAdding(context, ref, day: dayOf(moment), start: moment.hour * 60);
    }
  }

  void _showDay(DateTime day) {
    ref.read(calendarProvider.notifier)
      ..select(day)
      ..show(CalendarMode.day);
  }

  /// A block dropped elsewhere: it stays there while it is saved, at the same length — see
  /// [movedTo] —, and goes back if saving fails.
  Future<void> _onMoved(KalenderEvent original, KalenderEvent moved) async {
    if (original is! _Item || moved is! _Item) return;
    final block = original.block;
    if (block == null) return;

    _events.updateEvent(event: original, updatedEvent: moved);
    final start = moved.start.toLocal();
    final saved = await runAction(context, () async {
      await ref.read(blockEditorProvider).move(block, dayOf(start), minuteOfDay(start));
      return true;
    }, failure: context.t.planning.block.moveFailed);
    if (saved != true && mounted) _events.updateEvent(event: moved, updatedEvent: original);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(calendarProvider, _follow);
    ref.listen(justAddedProvider, (_, block) => _reveal(block));
    final t = context.t;
    final colors = context.theme.colors;
    final tiles = TileComponents(tileBuilder: (context, event, range) => _Tile(item: event as _Item));

    final calendar = KalenderView(
      eventsController: _events,
      kalenderController: _kalender,
      locale: TranslationProvider.of(context).flutterLocale,
      interaction: KalenderInteraction(
        allowResizing: false,
        allowEventCreation: false,
        modifyEventGesture: EventInteractionGesture.longPress,
      ),
      callbacks: KalenderCallbacks(
        onEventTapped: _onTap,
        onEventChanged: _onMoved,
        onTapped: _onEmptyTap,
        dateLabel: GestureCallbacks(onTap: (detail) => _showDay(detail.date)),
      ),
      components: KalenderComponents(
        multiDayComponents: MultiDayComponents(
          headerComponents: MultiDayHeaderComponents(
            dayHeaderStringBuilder: (context, date) => shortWeekday(t, date),
            weekNumberBuilder: (context, range) => const SizedBox.shrink(),
          ),
          bodyComponents: MultiDayBodyComponents(
            timelineStringBuilder: (context, time) => clockText(t, time.hour * 60 + time.minute),
          ),
        ),
        monthComponents: MonthComponents(
          headerComponents: MonthHeaderComponents(weekDayHeaderStringBuilder: (context, date) => shortWeekday(t, date)),
        ),
        scheduleComponents: ScheduleComponents(
          monthItemBuilder: (context, month) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpaces.page, vertical: AppSpaces.md),
            child: Text(monthText(t, month.start), style: context.headingText),
          ),
          emptyItemBuilder: (context, range) => Text(t.planning.emptyMonth, style: context.captionText),
        ),
      ),
      views: [
        MultiDayViewParts(
          header: MultiDayHeader(tileComponents: tiles),
          body: MultiDayBody(
            tileComponents: tiles,
            configuration: MultiDayBodyConfiguration(minimumTileHeight: defaultActivityMinutes * _heightPerMinute),
            snapping: const KalenderSnapping(
              snapIntervalMinutes: blockStepMinutes,
              snapToOtherEvents: false,
              snapToTimeIndicator: false,
            ),
          ),
        ),
        MonthViewParts(body: MonthBody(tileComponents: tiles)),
        ScheduleViewParts(
          body: ScheduleBody(
            tileComponents: ScheduleTileComponents(
              tileBuilder: (context, event, range) => _Tile(item: event as _Item, scheduled: true),
            ),
          ),
        ),
      ],
    );

    return Theme(
      data: ThemeData(
        colorScheme: ColorScheme(
          brightness: colors.brightness,
          primary: colors.primary,
          onPrimary: colors.primaryForeground,
          secondary: colors.secondary,
          onSecondary: colors.secondaryForeground,
          error: colors.error,
          onError: colors.errorForeground,
          surface: colors.background,
          onSurface: colors.foreground,
          onSurfaceVariant: colors.mutedForeground,
          surfaceContainerHighest: colors.muted,
          outline: colors.border,
          outlineVariant: colors.border,
        ),
        fontFamily: context.theme.typography.body.fontFamily,
        extensions: [
          KalenderThemeData(
            hourLinesStyle: HourLinesStyle(color: colors.border),
            daySeparatorStyle: DaySeparatorStyle(color: colors.border),
            timeIndicatorStyle: TimeIndicatorStyle(lineColor: colors.primary, circleColor: colors.primary),
            timelineStyle: TimelineStyle(textStyle: context.captionText),
            dayHeaderStyle: DayHeaderStyle(textStyle: context.captionText, numberTextStyle: context.labelText),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: _failed ? ErrorView(onRetry: () => ref.invalidate(periodItemsProvider(_period!))) : calendar,
      ),
    );
  }
}

/// [view]'s layout in kalender, opening on its day: the schedule month by month, a day, a few
/// days, a week from Monday, or a month.
ViewConfiguration _configurationOf(CalendarView view) {
  FloatingDateTime opening(ViewTransitionContext _) => FloatingDateTime.fromDateTime(view.day);

  return switch (view.mode) {
    CalendarMode.schedule => ScheduleViewConfiguration.paginated(initialDateTime: view.day, dateResolver: opening),
    CalendarMode.day => MultiDayViewConfiguration.singleDay(
      initialDateTime: view.day,
      dateResolver: opening,
      initialTimeOfDay: _openingTime,
      initialHeightPerMinute: _heightPerMinute,
    ),
    CalendarMode.days => MultiDayViewConfiguration.custom(
      name: 'Days ${view.dayCount}',
      numberOfDays: view.dayCount,
      initialDateTime: view.day,
      dateResolver: opening,
      initialTimeOfDay: _openingTime,
      initialHeightPerMinute: _heightPerMinute,
    ),
    CalendarMode.week => MultiDayViewConfiguration.week(
      initialDateTime: view.day,
      dateResolver: opening,
      initialTimeOfDay: _openingTime,
      initialHeightPerMinute: _heightPerMinute,
    ),
    CalendarMode.month => MonthViewConfiguration.singleMonth(initialDateTime: view.day, dateResolver: opening),
  };
}

/// A block or an event, as the calendar holds it. A block moves, held, and keeps its length; an
/// event is on every day it takes part of, above the hours, and does not move.
class _Item extends KalenderEvent {
  _Item.block(ScheduledBlock this.block, {required this.progress})
    : event = null,
      super(
        id: 'block:${block.id}',
        start: block.start,
        end: block.end,
        interaction: EventInteraction(allowStartResize: false, allowEndResize: false),
      );

  _Item.event(PlanningEvent this.event)
    : block = null,
      progress = BlockProgress.planned,
      super(
        id: 'event:${event.id}',
        start: event.start,
        end: event.end,
        isAllDay: true,
        interaction: EventInteraction.allowNone(),
      );

  _Item._({required this.block, required this.event, required this.progress, required super.start, required super.end});

  final ScheduledBlock? block;
  final PlanningEvent? event;

  /// Where an activity stands; see [blockRunsOf].
  final BlockProgress progress;

  @override
  _Item copyWithData({required DateTime start, required DateTime end}) =>
      _Item._(block: block, event: event, progress: progress, start: start, end: end);

  @override
  bool operator ==(Object other) =>
      super == other &&
      other is _Item &&
      identical(other.block, block) &&
      identical(other.event, event) &&
      other.progress == progress;

  @override
  int get hashCode => Object.hash(super.hashCode, block, event, progress);
}

/// An item's chip: its label, and its time under it where there is room — always in the schedule,
/// an event's days and status there.
class _Tile extends StatelessWidget {
  const _Tile({required this.item, this.scheduled = false});

  final _Item item;
  final bool scheduled;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final (label, kind, time) = switch (item) {
      _Item(:final block?) => (block.label, chipKindOf(block), blockTimes(t, block)),
      _Item(:final event?) => (event.name, ChipKind.event, eventSubtitle(t, event)),
      _ => ('', ChipKind.event, ''),
    };

    return LayoutBuilder(
      builder: (context, constraints) => PlanningChip(
        label: label,
        kind: kind,
        progress: item.progress,
        time: scheduled || constraints.maxHeight >= _tallTile ? time : null,
      ),
    );
  }
}
