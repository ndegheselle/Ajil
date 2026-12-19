import 'package:ajil/features/activities/routes.dart';
import 'package:ajil/features/activities/ui/quick_mode_button.dart';
import 'package:ajil/features/create/routes.dart';
import 'package:ajil/features/follow_up/routes.dart';
import 'package:ajil/features/pedagogy/home/routes.dart';
import 'package:ajil/features/planning/routes.dart';
import 'package:ajil/features/user/ui/me/me_button.dart';
import 'package:ajil/ui/i18n/strings.g.dart';
import 'package:ajil/ui/shell/layout.dart';
import 'package:ajil/ui/shell/page.dart';
import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';

/// A tab: its icon, its name, and the location of its first screen.
typedef AppTab = ({IconData icon, String label, String root});

/// The five tabs, in the order of the router's branches: the dock and the sidebar both list them.
List<AppTab> appTabs(BuildContext context) {
  final t = context.t.app.dock;

  return [
    (icon: FLucideIcons.layoutGrid, label: t.catalogue, root: ActivitiesRoutes.catalogue),
    (icon: FLucideIcons.calendarDays, label: t.planning, root: PlanningRoutes.tab),
    (icon: FLucideIcons.plus, label: t.create, root: CreateRoutes.tab),
    (icon: FLucideIcons.clock, label: t.followUp, root: FollowUpRoutes.tab),
    (icon: FLucideIcons.target, label: t.pedagogy, root: PedagogyRoutes.tab),
  ];
}

/// The tabs' frame. On a phone: the current tab above the dock, and every tab page's header given
/// its two buttons, so no tab page has to know quick mode or the profile menu. On a wide screen the
/// app's layout draws the tabs and those buttons in its sidebar, so this adds nothing.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    if (context.isWide) return TabHeaderActions(actions: const [], child: shell);

    return Column(
      children: [
        Expanded(
          child: TabHeaderActions(actions: const [QuickModeButton(), ProfileMenuButton()], child: shell),
        ),
        FBottomNavigationBar(
          index: shell.currentIndex,
          safeAreaBottom: true,
          // Tapping the current tab goes back to its root.
          onChange: (index) => shell.goBranch(index, initialLocation: index == shell.currentIndex),
          children: [
            for (final tab in appTabs(context)) FBottomNavigationBarItem(icon: Icon(tab.icon), label: Text(tab.label)),
          ],
        ),
      ],
    );
  }
}
