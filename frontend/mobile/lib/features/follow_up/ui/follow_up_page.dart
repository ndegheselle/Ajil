import 'package:ajil/features/activities/routes.dart';
import 'package:ajil/features/follow_up/models/history.dart';
import 'package:ajil/features/follow_up/state/history.dart';
import 'package:ajil/features/planning/ui/planning_text.dart';
import 'package:ajil/ui/async/async_view.dart';
import 'package:ajil/ui/content/surfaces.dart';
import 'package:ajil/ui/i18n/strings.g.dart';
import 'package:ajil/ui/shell/page.dart';
import 'package:ajil/ui/theme/brand.dart';
import 'package:ajil/ui/theme/tokens.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';

/// The Suivi tab's segments: *À faire* (C01), *Bilans* (C04), *Historique* (C05).
enum FollowUpSegment { history, toDo, reviews }

/// The Suivi tab. Only *Historique* is built: the other segments need tasks and bilans, which do
/// not exist yet.
class FollowUpPage extends StatelessWidget {
  const FollowUpPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t.followUp;

    Widget body(FollowUpSegment segment) => switch (segment) {
      FollowUpSegment.toDo => const ComingSoonView(wireframe: 'C01'),
      FollowUpSegment.reviews => const ComingSoonView(wireframe: 'C04'),
      FollowUpSegment.history => const _History(),
    };

    return AppPage(
      rubric: Rubric.followUp,
      header: TabHeader(title: t.screens.tab),
      // The gutter is the tabs': it insets their bar and every segment alike.
      body: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpaces.page, AppSpaces.spacing, AppSpaces.page, 0),
        child: FTabs(
          expands: true,
          scrollable: true,
          children: [
            for (final segment in FollowUpSegment.values)
              .entry(label: Text(t.segments[segment.name]!), child: body(segment)),
          ],
        ),
      ),
    );
  }
}

/// Every run, the latest first, in one group of tiles. A finished run opens its activity's sheet;
/// one left halfway resumes at its step.
class _History extends ConsumerWidget {
  const _History();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.followUp.history;

    void open(HistoryEntry entry) {
      if (entry.state == RunState.finished) {
        context.push(ActivitiesRoutes.activity(entry.activityId));
        return;
      }
      ref.read(runRecorderProvider).resume(entry);
      context.push(ActivitiesRoutes.run(entry.activityId, entry.step));
    }

    return AsyncView(
      value: ref.watch(historyProvider),
      onRetry: () => ref.invalidate(historyProvider),
      data: (entries) => entries.isEmpty
          ? EmptyState(icon: FLucideIcons.history, message: t.empty)
          : SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: AppSpaces.page),
              child: FTileGroup(
                children: [
                  for (final entry in entries)
                    .tile(
                      prefix: Icon(
                        entry.state == RunState.finished ? FLucideIcons.circleCheck : FLucideIcons.circleDashed,
                      ),
                      title: Text(entry.activityName.isEmpty ? t.unavailable : entry.activityName),
                      subtitle: Text(_subtitle(context.t, entry)),
                      suffix: const Icon(FLucideIcons.chevronRight),
                      onPress: () => open(entry),
                    ),
                ],
              ),
            ),
    );
  }
}

/// When the run started, after the step it was left at if it is not finished:
/// *Étape 3 · 21 novembre 2026 · 9h30*.
String _subtitle(Translations t, HistoryEntry entry) {
  final started = _startedText(t, entry.startedAt);
  if (entry.state == RunState.finished || entry.step == 0) return started;
  return '${t.followUp.history.resume(step: entry.step)} · $started';
}

/// *21 novembre 2026 · 9h30*.
String _startedText(Translations t, DateTime started) {
  final dates = t.planning.dates;
  final day = dates.day(day: started.day, month: dates.months[started.month - 1]);
  return '${dates.withYear(date: day, year: started.year)} · ${clockText(t, started.hour * 60 + started.minute)}';
}