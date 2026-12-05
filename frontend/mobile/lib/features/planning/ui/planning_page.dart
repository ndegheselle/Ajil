import 'package:ajil/features/planning/models/calendar.dart';
import 'package:ajil/features/planning/models/scheduled_block.dart';
import 'package:ajil/features/planning/state/planning.dart';
import 'package:ajil/features/planning/ui/block/block_sheet.dart';
import 'package:ajil/features/planning/ui/calendar/calendar_pager.dart';
import 'package:ajil/features/planning/ui/calendar/day_strip.dart';
import 'package:ajil/features/planning/ui/calendar/month_grid.dart';
import 'package:ajil/features/planning/ui/calendar/planning_header.dart';
import 'package:ajil/features/planning/ui/calendar/schedule_list.dart';
import 'package:ajil/features/planning/ui/calendar/time_grid.dart';
import 'package:ajil/ui/i18n/strings.g.dart';
import 'package:ajil/ui/shell/page.dart';
import 'package:ajil/ui/theme/tokens.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';

/// The Planning tab (B01): the user's events and blocks as a calendar app shows them — what is
/// coming, a day, a few days, a week or a month. A swipe goes to the next period; *+* adds a
/// block on the day chosen.
class PlanningPage extends ConsumerStatefulWidget {
  const PlanningPage({super.key});

  @override
  ConsumerState<PlanningPage> createState() => _PlanningPageState();
}

class _PlanningPageState extends ConsumerState<PlanningPage> {
  final _hourScroll = HourScroll();

  @override
  Widget build(BuildContext context) {
    final view = ref.watch(calendarProvider);
    final timePager = CalendarPager(
      view: view,
      pageBuilder: (page) => TimeGrid(view: page, hourScroll: _hourScroll),
    );

    final body = switch (view.mode) {
      CalendarMode.schedule => ScheduleList(view: view),
      CalendarMode.month => CalendarPager(
        view: view,
        pageBuilder: (page) => MonthGrid(view: page),
      ),
      CalendarMode.day => Column(
        children: [
          DayStrip(day: view.day),
          Expanded(child: timePager),
        ],
      ),
      _ => timePager,
    };

    return AppPage(
      header: const PlanningHeader(),
      body: Stack(
        children: [
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.only(top: AppSpaces.sm),
              child: body,
            ),
          ),
          Positioned(
            right: AppSpaces.page,
            bottom: AppSpaces.page,
            child: FButton.icon(
              variant: .primary,
              semanticsLabel: context.t.planning.add,
              onPress: () => startAdding(context, ref, day: view.day, start: defaultStartMinutes),
              child: const Icon(FLucideIcons.plus, size: 24),
            ),
          ),
        ],
      ),
    );
  }
}
