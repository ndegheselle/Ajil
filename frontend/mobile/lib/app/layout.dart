import 'package:ajil/app/shell.dart';
import 'package:ajil/features/activities/routes.dart';
import 'package:ajil/features/activities/ui/quick_mode_button.dart';
import 'package:ajil/features/user/ui/me/me_button.dart';
import 'package:ajil/ui/shell/layout.dart';
import 'package:ajil/ui/theme/text.dart';
import 'package:ajil/ui/theme/tokens.dart';
import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';

/// The frame around every screen of a signed-in user, as `Desktop.layout.vue` is the back
/// office's: the router hangs those screens under it, and none of them knows it.
///
/// On a phone it adds nothing: the dock is the tabs' own ([AppShell]), and a full-screen view
/// covers it. On a wide screen the tabs are a sidebar, and every screen — a full-screen view
/// too — opens beside it.
class AppLayout extends StatelessWidget {
  const AppLayout({super.key, required this.location, required this.tabs, required this.child});

  /// Where the router is, to show which tab it is in.
  final String location;

  /// The tabs' shell, to move between them as the dock does. Not mounted when the app was opened
  /// straight on a full-screen view.
  final GlobalKey<StatefulNavigationShellState> tabs;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Mode rapide is immersive: no sidebar either. Read from the router, as a view pushed over
    // another does not change [location].
    final router = GoRouter.of(context);
    final immersive = router.routerDelegate.currentConfiguration.last.matchedLocation == ActivitiesRoutes.quick;
    final wide = context.isWide;

    // The screen keeps its key as the sidebar comes and goes, so a window widened or narrowed
    // past the breakpoint keeps every tab's history and the view open.
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (wide && !immersive) _Sidebar(location: location, tabs: tabs),
        Expanded(key: const ValueKey('screen'), child: child),
      ],
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.location, required this.tabs});

  final String location;
  final GlobalKey<StatefulNavigationShellState> tabs;

  @override
  Widget build(BuildContext context) {
    final entries = appTabs(context);
    final shell = tabs.currentState;
    // A view over the tabs — an activity, a setting — leaves the tab it came from selected.
    final current = _tabAt(entries, location) ?? shell?.currentIndex;

    void open(int index) {
      if (shell == null) return context.go(entries[index].root);
      // Choosing the current tab goes back to its root, as the dock does.
      shell.goBranch(index, initialLocation: index == current);
    }

    return FSidebar(
      header: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpaces.page, AppSpaces.page, AppSpaces.page, AppSpaces.sm),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text('Ajil', style: context.titleText),
        ),
      ),
      footer: const Padding(
        padding: EdgeInsets.all(AppSpaces.sm),
        child: Row(spacing: AppSpaces.xs, children: [QuickModeButton(), ProfileMenuButton()]),
      ),
      children: [
        FSidebarGroup(
          children: [
            for (final (index, tab) in entries.indexed)
              FSidebarItem(
                icon: Icon(tab.icon),
                label: Text(tab.label),
                selected: index == current,
                onPress: () => open(index),
              ),
          ],
        ),
      ],
    );
  }
}

/// The tab [location] is in: its first screen, or one under it.
int? _tabAt(List<AppTab> tabs, String location) {
  final index = tabs.indexWhere((tab) => location == tab.root || location.startsWith('${tab.root}/'));
  return index == -1 ? null : index;
}
