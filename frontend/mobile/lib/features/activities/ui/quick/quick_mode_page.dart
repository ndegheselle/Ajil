import 'package:ajil/features/activities/models/activity.dart';
import 'package:ajil/features/activities/routes.dart';
import 'package:ajil/features/activities/state/quick_mode.dart';
import 'package:ajil/features/activities/ui/quick/quick_game_card.dart';
import 'package:ajil/features/activities/ui/quick/swipe_deck.dart';
import 'package:ajil/features/follow_up/state/history.dart';
import 'package:ajil/ui/async/async_view.dart';
import 'package:ajil/ui/async/run_action.dart';
import 'package:ajil/ui/content/surfaces.dart';
import 'package:ajil/ui/i18n/strings.g.dart';
import 'package:ajil/ui/inputs/fields.dart';
import 'package:ajil/ui/shell/page.dart';
import 'package:ajil/ui/theme/text.dart';
import 'package:ajil/ui/theme/tokens.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';

/// Mode rapide (A06): a game right now for the players present, one card at a time. It never
/// sends to the catalogue on its own: only its header's button does.
class QuickModePage extends ConsumerWidget {
  const QuickModePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.activities;

    return AppPage(
      header: BackHeader(
        title: t.screens.quick,
        // Opened straight from a link, there is nothing to go back to.
        onBack: () => context.canPop() ? context.pop() : context.go(ActivitiesRoutes.catalogue),
        trailing: [
          FButton.icon(
            variant: .ghost,
            semanticsLabel: t.quick.explore,
            onPress: () => context.go(ActivitiesRoutes.catalogue),
            child: const Icon(FLucideIcons.layoutGrid),
          ),
        ],
      ),
      body: const Padding(
        padding: EdgeInsets.all(AppSpaces.page),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpaces.lg,
          children: [
            _Participants(),
            Expanded(child: _Proposal()),
          ],
        ),
      ),
    );
  }
}

/// *− 10 joueurs +*, the number also typed for a big group.
class _Participants extends ConsumerWidget {
  const _Participants();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.activities.quick;
    final participants = ref.watch(quickModeProvider.select((quick) => quick.participants));
    final notifier = ref.read(quickModeProvider.notifier);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: AppSpaces.sm,
      children: [
        FButton.icon(
          semanticsLabel: t.fewer,
          onPress: participants == null || participants <= 1 ? null : () => notifier.setParticipants(participants - 1),
          child: const Icon(FLucideIcons.minus),
        ),
        SizedBox(
          width: 72,
          child: CountField(
            value: participants,
            semanticsLabel: t.participants,
            onChanged: (value) {
              if (value != null) notifier.setParticipants(value);
            },
          ),
        ),
        Text(t.players(n: participants ?? 0), style: context.bodyText),
        FButton.icon(
          semanticsLabel: t.more,
          onPress: participants == null ? null : () => notifier.setParticipants(participants + 1),
          child: const Icon(FLucideIcons.plus),
        ),
      ],
    );
  }
}

class _Proposal extends ConsumerWidget {
  const _Proposal();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.activities;
    final quick = ref.watch(quickModeProvider);
    final notifier = ref.read(quickModeProvider.notifier);
    final game = quick.current;

    if (game == null) {
      if (quick.failed) return ErrorView(onRetry: notifier.retry);
      if (quick.empty) return EmptyState(icon: FLucideIcons.users, message: t.quick.none);
      return const LoadingView();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpaces.md,
      children: [
        Expanded(
          child: Padding(
            // Room for the corners of the cards turned behind.
            padding: const EdgeInsets.symmetric(horizontal: AppSpaces.lg, vertical: AppSpaces.md),
            child: SwipeDeck(
              onNext: quick.canPass ? notifier.pass : null,
              onPrevious: quick.canGoBack ? notifier.back : null,
              builder: (context, next) => QuickGameCard(
                key: ValueKey(game.id),
                activity: game,
                onPass: next,
                onStart: () => _start(context, ref, game),
              ),
            ),
          ),
        ),
        FButton(
          variant: .ghost,
          mainAxisSize: MainAxisSize.min,
          onPress: quick.canGoBack ? notifier.back : null,
          prefix: const Icon(FLucideIcons.undo2),
          child: Text(t.run.previous),
        ),
      ],
    );
  }

  /// *Lancer*: the guided mode, over this screen, so leaving the run comes back here.
  Future<void> _start(BuildContext context, WidgetRef ref, ActivityData game) async {
    // The run opens even when its start could not be saved.
    await runAction(
      context,
      () => ref.read(runRecorderProvider).start(game.id),
      failure: context.t.activities.run.historyRefused,
    );
    if (context.mounted) context.push(ActivitiesRoutes.run(game.id, 1));
  }
}
