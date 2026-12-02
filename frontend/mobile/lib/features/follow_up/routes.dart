import 'package:ajil/features/follow_up/ui/follow_up_page.dart';
import 'package:ajil/ui/shell/pages.dart';
import 'package:go_router/go_router.dart';

abstract final class FollowUpRoutes {
  static const tab = '/follow-up';
}

/// The dock tab's root.
final followUpTab = GoRoute(
  path: FollowUpRoutes.tab,
  pageBuilder: (context, state) => tabPage(state, const FollowUpPage()),
);

final followUpRoutes = <GoRoute>[];
