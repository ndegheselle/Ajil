import 'dart:async';

import 'package:ajil/features/activities/models/activity.dart';
import 'package:ajil/features/activities/models/run.dart';
import 'package:ajil/features/activities/routes.dart';
import 'package:ajil/features/activities/state/catalogue.dart';
import 'package:ajil/features/activities/state/run_checklist.dart';
import 'package:ajil/features/activities/ui/_parts/step_content.dart';
import 'package:ajil/features/activities/ui/activity/workshop_sheet.dart';
import 'package:ajil/features/follow_up/state/history.dart';
import 'package:ajil/ui/async/run_action.dart';
import 'package:ajil/ui/async/async_view.dart';
import 'package:ajil/ui/content/surfaces.dart';
import 'package:ajil/ui/i18n/strings.g.dart';
import 'package:ajil/ui/shell/page.dart';
import 'package:ajil/ui/theme/text.dart';
import 'package:ajil/ui/theme/tokens.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';

/// Guided mode (A07, A15): the steps the author wrote, one to a page. The step is in the route,
/// and moving replaces it, so the whole run is one entry of the navigation: leaving it goes back to the
/// sheet. A step's stations open in a sheet over it, so the run stays where it is. The last step's
/// *Terminer* records the run as finished in the history, then replaces the run with the feedback
/// screen.
class RunPage extends ConsumerWidget {
  const RunPage({super.key, required this.activityId, required this.stepParam});

  final String activityId;
  final String? stepParam;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activity = ref.watch(activityProvider(activityId));
    final loaded = activity.value;

    if (loaded == null) {
      return AppPage(
        header: const BackHeader(title: ''),
        body: AsyncView(value: activity, data: (_) => const ErrorView()),
      );
    }

    if (loaded.steps.isEmpty) {
      return AppPage(
        header: BackHeader(title: loaded.name),
        body: EmptyState(icon: FLucideIcons.circleQuestionMark, message: context.t.activities.run.empty),
      );
    }

    final index = runStepIndexOf(stepParam, loaded.steps.length);
    return _Run(activity: loaded, index: index);
  }
}

class _Run extends ConsumerWidget {
  const _Run({required this.activity, required this.index});

  final ActivityData activity;
  final int index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.activities;
    final steps = activity.steps;
    final step = steps[index];
    final isLast = index == steps.length - 1;
    final ticked = ref.watch(runChecklistProvider(activity.id));
    final stations = stationsOf(step, activity);

    void goTo(int index) {
      // Saved behind the move, which never waits for it: a step not saved only means the run
      // resumes from an earlier one.
      unawaited(ref.read(runRecorderProvider).reach(activity.id, index + 1).catchError((_) {}));
      context.replace(ActivitiesRoutes.run(activity.id, index + 1));
    }

    return AppPage(
      header: BackHeader(title: activity.name),
      body: PageScroll(
        // A new scroll position for each step: it opens at its top, on its instructions.
        key: ValueKey(step.id),
        children: [
          Text(
            t.run.step(current: index + 1, total: steps.length).toUpperCase(),
            style: context.overlineText,
          ),
          Text(step.title.isEmpty ? t.stepKind[step.kind.name]! : step.title, style: context.titleText),
          StepContent(
            step: step,
            ticked: ticked[step.id] ?? const {},
            onTick: (action) => ref.read(runChecklistProvider(activity.id).notifier).toggle(step.id, action),
          ),
          if (stations.isNotEmpty)
            FTileGroup(
              label: Text(t.run.stations),
              // The page scrolls, not the group.
              physics: const NeverScrollableScrollPhysics(),
              divider: .full,
              children: [
                // A sheet over the step, so each leader reads their station without leaving the run.
                for (final (index, station) in stations.indexed)
                  FTile(
                    title: Text(station.name),
                    subtitle: station.theme.isEmpty ? null : Text(station.theme),
                    details: station.adultsRequired > 0 ? Text(t.sheet.adults(count: station.adultsRequired)) : null,
                    suffix: const Icon(FLucideIcons.chevronRight),
                    onPress: () => showWorkshopSheet(context, workshops: stations, index: index),
                  ),
              ],
            ),
        ],
      ),
      actions: BottomActionBar(
        children: [
          Row(
            spacing: AppSpaces.sm,
            children: [
              Expanded(
                child: FButton(
                  variant: .outline,
                  size: .lg,
                  onPress: index > 0 ? () => goTo(index - 1) : null,
                  child: Text(t.run.previous),
                ),
              ),
              Expanded(
                child: isLast
                    ? FButton(
                        size: .lg,
                        onPress: () async {
                          // The feedback opens even when the run could not be saved as finished.
                          await runAction(
                            context,
                            () => ref.read(runRecorderProvider).finish(activity.id),
                            failure: t.run.historyRefused,
                          );
                          if (!context.mounted) return;
                          // The next run of the activity starts with nothing ticked.
                          ref.invalidate(runChecklistProvider(activity.id));
                          context.replace(ActivitiesRoutes.feedback(activity.id));
                        },
                        child: Text(t.run.finish),
                      )
                    : FButton(size: .lg, onPress: () => goTo(index + 1), child: Text(t.run.next)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
