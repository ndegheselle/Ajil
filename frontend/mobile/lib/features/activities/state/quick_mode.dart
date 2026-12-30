import 'dart:math';

import 'package:ajil/core/data/crud.dart';
import 'package:ajil/features/activities/api/activities_api.dart';
import 'package:ajil/features/activities/models/activity.dart';
import 'package:ajil/features/activities/models/catalogue_filters.dart';
import 'package:ajil/features/activities/models/quick_mode.dart';
import 'package:ajil/features/user/models/user.dart';
import 'package:ajil/features/user/state/filter_defaults.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Mixes each page of games, so the same one does not always come first. Null keeps the order.
final quickModeRandomProvider = Provider<Random?>((ref) => Random());

class QuickMode {
  const QuickMode({
    this.participants,
    this.games = const [],
    this.index = 0,
    this.total,
    this.loading = false,
    this.failed = false,
  });

  /// Null until the profile has been read.
  final int? participants;

  /// The compatible games read so far.
  final List<ActivityData> games;
  final int index;

  /// Null until the backend answered.
  final int? total;
  final bool loading;
  final bool failed;

  ActivityData? get current => index < games.length ? games[index] : null;
  bool get empty => total == 0;
  bool get canPass => (total ?? 0) > 1;
  bool get canGoBack => index > 0;

  QuickMode copyWith({List<ActivityData>? games, int? index, int? total, bool? loading, bool? failed}) => QuickMode(
    participants: participants,
    games: games ?? this.games,
    index: index ?? this.index,
    total: total ?? this.total,
    loading: loading ?? this.loading,
    failed: failed ?? this.failed,
  );
}

const quickModePageSize = 12;

/// The games proposed for the players present, one at a time, read a page ahead of the one shown.
/// The number starts from the profile; correcting it starts over and is not saved there.
class QuickModeNotifier extends Notifier<QuickMode> {
  /// Which number the games are for: a page asked for an older one is dropped.
  int _generation = 0;
  int _page = 0;

  @override
  QuickMode build() {
    Future.microtask(_start);
    return const QuickMode();
  }

  Future<void> _start() async {
    FilterDefaults? defaults;
    try {
      defaults = await ref.read(filterDefaultsProvider.future);
    } catch (_) {
      // Unreadable profile: the fallback number, which the leader can correct.
    }
    if (!ref.mounted || state.participants != null) return;
    setParticipants(quickModeParticipants(defaults));
  }

  void setParticipants(int participants) {
    if (participants < 1 || participants == state.participants) return;

    _generation += 1;
    _page = 0;
    state = QuickMode(participants: participants);
    _loadMore();
  }

  /// *Passer*: the next compatible game.
  Future<void> pass() async {
    if (!state.canPass) return;

    final asked = _generation;
    var next = indexAfterPass(state.index, loaded: state.games.length, total: state.total!);
    if (next == null) {
      await _loadMore();
      if (!ref.mounted || asked != _generation || state.failed) return;
      next = indexAfterPass(state.index, loaded: state.games.length, total: state.total!);
    }
    if (next == null) return;

    state = state.copyWith(index: next);
    if (state.games.length - next <= 2) await _loadMore();
  }

  /// Back to the game passed just before.
  void back() {
    if (state.canGoBack) state = state.copyWith(index: state.index - 1);
  }

  Future<void> retry() {
    state = state.copyWith(failed: false);
    return _loadMore();
  }

  /// The read in flight, which a second caller waits for rather than asking twice.
  Future<void>? _reading;
  int _readingGeneration = 0;

  Future<void> _loadMore() {
    final total = state.total;
    if (state.failed || (total != null && state.games.length >= total)) return Future.value();
    if (state.loading && _readingGeneration == _generation) return _reading ?? Future.value();

    _readingGeneration = _generation;
    return _reading = _read(_generation);
  }

  Future<void> _read(int asked) async {
    final participants = state.participants!;
    state = state.copyWith(loading: true);

    try {
      final page = await ref
          .read(activitiesApiProvider)
          .catalogue(
            CatalogueFilters(participants: participants),
            '',
            PageRequest(page: _page + 1, perPage: quickModePageSize),
          );
      if (!ref.mounted || asked != _generation) return;
      _page += 1;

      final known = {for (final game in state.games) game.id};
      final added = [
        for (final game in page.items)
          if (!known.contains(game.id)) game,
      ];
      final random = ref.read(quickModeRandomProvider);
      if (random != null) added.shuffle(random);

      final games = [...state.games, ...added];
      // A page with nothing new: what is read is all there is, however many were counted.
      state = state.copyWith(games: games, total: added.isEmpty ? games.length : page.total, loading: false);
    } catch (_) {
      if (!ref.mounted || asked != _generation) return;
      state = state.copyWith(loading: false, failed: true);
    }
  }
}

final quickModeProvider = NotifierProvider.autoDispose<QuickModeNotifier, QuickMode>(QuickModeNotifier.new);
