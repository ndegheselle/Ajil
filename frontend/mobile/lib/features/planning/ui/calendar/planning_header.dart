import 'package:ajil/features/planning/models/calendar.dart';
import 'package:ajil/features/planning/state/planning.dart';
import 'package:ajil/features/planning/ui/calendar_dates.dart';
import 'package:ajil/features/planning/ui/planning_text.dart';
import 'package:ajil/ui/i18n/strings.g.dart';
import 'package:ajil/ui/shell/page.dart';
import 'package:ajil/ui/theme/text.dart';
import 'package:ajil/ui/theme/tokens.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';

/// The planning's header: the month shown, which opens a calendar to pick a day; *today*; the
/// view menu; then the shell's actions.
class PlanningHeader extends ConsumerWidget {
  const PlanningHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(calendarProvider);
    final today = ref.watch(todayProvider);

    return Padding(
      padding: const .fromLTRB(AppSpaces.page, AppSpaces.page, AppSpaces.page, 0),
      child: Row(
        spacing: AppSpaces.xs,
        children: [
          Expanded(
            child: _DateButton(view: view, today: today),
          ),
          FTooltip(
            tipBuilder: (context, _) => Text(context.t.planning.today),
            child: FButton.icon(
              variant: .ghost,
              semanticsLabel: context.t.planning.today,
              onPress: ref.read(calendarProvider.notifier).showToday,
              child: _TodayIcon(day: today.day),
            ),
          ),
          _ViewMenu(view: view),
          ...TabHeaderActions.of(context),
        ],
      ),
    );
  }
}

/// Today's date in a box, as a calendar app draws it.
class _TodayIcon extends StatelessWidget {
  const _TodayIcon({required this.day});

  final int day;

  @override
  Widget build(BuildContext context) => Container(
    width: 22,
    height: 22,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      border: Border.all(color: context.theme.colors.foreground, width: 1.5),
      borderRadius: context.theme.style.borderRadius.sm,
    ),
    child: Text('$day', style: context.overlineText.copyWith(color: context.theme.colors.foreground)),
  );
}

/// The month shown, large, with a chevron: it opens a calendar on the day chosen, and a day tapped
/// is chosen.
class _DateButton extends ConsumerWidget {
  const _DateButton({required this.view, required this.today});

  final CalendarView view;
  final DateTime today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final day = toCalendarDate(view.day);

    return FPopover(
      popoverBuilder: (context, controller) => FCalendar.grid(
        control: FGridCalendarControl(initial: day, today: toCalendarDate(today)),
        // The selection follows the day chosen: a tap is read by onDayPress.
        selectionControl: .liftedSingle(value: day, toggleable: false, onChange: (_) {}),
        onDayPress: (date) {
          ref.read(calendarProvider.notifier).select(fromCalendarDate(date));
          controller.hide();
        },
      ),
      builder: (context, controller, _) => Semantics(
        button: true,
        label: context.t.planning.pickDate,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: controller.toggle,
          child: Row(
            spacing: AppSpaces.xs,
            children: [
              Flexible(
                child: Text(
                  viewTitle(context.t, view, today),
                  style: context.titleText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const Icon(FLucideIcons.chevronDown, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

/// The modes the planning shows by, in a menu opened from an icon. *Plusieurs jours* says how
/// many, which its − and + change.
class _ViewMenu extends ConsumerWidget {
  const _ViewMenu({required this.view});

  final CalendarView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.planning;
    final notifier = ref.read(calendarProvider.notifier);

    String title(CalendarMode mode) => mode == CalendarMode.days ? t.dayCount(n: view.dayCount) : t.modes[mode.name]!;

    return FPopoverMenu(
      menuAnchor: .topRight,
      childAnchor: .bottomRight,
      menuBuilder: (context, controller, _) => [
        FItemGroup(
          children: [
            for (final mode in CalendarMode.values)
              FItem(
                title: Text(title(mode)),
                selected: mode == view.mode,
                suffix: mode == CalendarMode.days
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FButton.icon(
                            variant: .ghost,
                            size: .sm,
                            semanticsLabel: t.fewerDays,
                            onPress: view.dayCount > minDayCount ? () => notifier.showDays(view.dayCount - 1) : null,
                            child: const Icon(FLucideIcons.minus),
                          ),
                          FButton.icon(
                            variant: .ghost,
                            size: .sm,
                            semanticsLabel: t.moreDays,
                            onPress: view.dayCount < maxDayCount ? () => notifier.showDays(view.dayCount + 1) : null,
                            child: const Icon(FLucideIcons.plus),
                          ),
                        ],
                      )
                    : (mode == view.mode ? const Icon(FLucideIcons.check) : null),
                onPress: () {
                  notifier.show(mode);
                  controller.hide();
                },
              ),
          ],
        ),
      ],
      builder: (context, controller, _) => FButton.icon(
        variant: .ghost,
        semanticsLabel: t.view,
        onPress: controller.toggle,
        child: Icon(switch (view.mode) {
          CalendarMode.schedule => FLucideIcons.list,
          CalendarMode.day => FLucideIcons.calendar1,
          CalendarMode.days => FLucideIcons.calendarRange,
          CalendarMode.week => FLucideIcons.calendarDays,
          CalendarMode.month => FLucideIcons.calendar,
        }),
      ),
    );
  }
}
