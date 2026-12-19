import 'package:ajil/features/planning/models/scheduled_block.dart';
import 'package:ajil/features/planning/state/planning.dart';
import 'package:ajil/features/planning/ui/block/block_page.dart';
import 'package:ajil/features/planning/ui/calendar/planning_calendar.dart';
import 'package:ajil/features/planning/ui/calendar/planning_header.dart';
import 'package:ajil/ui/i18n/strings.g.dart';
import 'package:ajil/ui/shell/page.dart';
import 'package:ajil/ui/theme/brand.dart';
import 'package:ajil/ui/theme/tokens.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';

/// The Planning tab (B01): the user's events and blocks as a calendar app shows them — what is
/// coming, a day, a few days, a week or a month. A swipe goes to the next period; *+* adds a
/// block on the day chosen.
class PlanningPage extends ConsumerWidget {
  const PlanningPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppPage(
      rubric: Rubric.planning,
      fillsWidth: true,
      header: const PlanningHeader(),
      body: Stack(
        children: [
          const Positioned.fill(
            child: Padding(
              padding: EdgeInsets.only(top: AppSpaces.sm),
              child: PlanningCalendar(),
            ),
          ),
          Positioned(
            right: AppSpaces.page,
            bottom: AppSpaces.page,
            child: FButton.icon(
              variant: .primary,
              semanticsLabel: context.t.planning.add,
              onPress: () => startAdding(context, ref, day: ref.read(calendarProvider).day, start: defaultStartMinutes),
              child: const Icon(FLucideIcons.plus, size: 24),
            ),
          ),
        ],
      ),
    );
  }
}
