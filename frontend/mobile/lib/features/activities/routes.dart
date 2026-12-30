import 'package:ajil/features/activities/ui/activity/activity_page.dart';
import 'package:ajil/features/activities/ui/catalogue/catalogue_page.dart';
import 'package:ajil/features/activities/ui/preparation/preparation_page.dart';
import 'package:ajil/features/activities/ui/quick/quick_mode_page.dart';
import 'package:ajil/features/activities/ui/run/feedback_page.dart';
import 'package:ajil/features/activities/ui/run/run_page.dart';
import 'package:ajil/ui/shell/pages.dart';
import 'package:go_router/go_router.dart';

abstract final class ActivitiesRoutes {
  static const catalogue = '/catalogue';
  static const quick = '/quick';
  static String activity(String id) => '/activities/$id';
  static String preparation(String id) => '/activities/$id/preparation';

  /// [step] is 1-based, as the user counts.
  static String run(String id, int step) => '/activities/$id/run/$step';
  static String feedback(String id) => '/activities/$id/feedback';
}

/// The Catalogue tab's root.
final catalogueTab = GoRoute(
  path: ActivitiesRoutes.catalogue,
  pageBuilder: (context, state) => tabPage(state, const CataloguePage()),
);

final activitiesRoutes = <GoRoute>[
  fullScreenRoute('/activities/:id', (context, state) => ActivityPage(activityId: state.pathParameters['id']!)),
  fullScreenRoute(
    '/activities/:id/run/:step',
    (context, state) => RunPage(activityId: state.pathParameters['id']!, stepParam: state.pathParameters['step']),
  ),
  fullScreenRoute(
    '/activities/:id/feedback',
    (context, state) => FeedbackPage(activityId: state.pathParameters['id']!),
  ),
  fullScreenRoute(
    '/activities/:id/preparation',
    (context, state) => PreparationPage(activityId: state.pathParameters['id']!),
  ),
  // Immersive: the layout drops the sidebar on it.
  fullScreenRoute(ActivitiesRoutes.quick, (context, state) => const QuickModePage()),
];
