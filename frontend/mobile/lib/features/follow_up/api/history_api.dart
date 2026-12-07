import 'package:ajil/backend/backend.dart';
import 'package:ajil/core/data/crud.dart';
import 'package:ajil/core/data/filters.dart';
import 'package:ajil/core/data/mapper.dart';
import 'package:ajil/features/follow_up/api/history_mapper.dart';
import 'package:ajil/features/follow_up/models/history.dart';
import 'package:riverpod/riverpod.dart';

/// A user's runs. The `user_activity_history` rules keep each to its user.
class HistoryApi {
  const HistoryApi(this._history);

  final DataCrud<HistoryEntry> _history;

  /// As many as one screen lists.
  static const _limit = 200;

  /// The user's runs, the latest first.
  Future<List<HistoryEntry>> of(String user) async {
    final found = await _history.filter(
      FilterGroup([Filter('user', user, operator: FilterOperator.equals)]),
      const PageRequest(page: 1, perPage: _limit, sort: '-created'),
    );
    return found.items;
  }

  /// The user's latest run of the activity still started, or null.
  Future<HistoryEntry?> latestStarted(String user, String activity) async {
    final found = await _history.filter(
      FilterGroup([
        Filter('user', user, operator: FilterOperator.equals),
        Filter('activity', activity, operator: FilterOperator.equals),
        Filter('state', constantOf(RunState.started), operator: FilterOperator.equals),
      ]),
      const PageRequest(page: 1, perPage: 1, sort: '-created'),
    );
    return found.items.firstOrNull;
  }

  /// The user's runs started from any of [blocks]. None for no blocks.
  Future<List<HistoryEntry>> forBlocks(String user, Iterable<String> blocks) async {
    final wanted = blocks.toSet().toList();
    if (wanted.isEmpty) return const [];
    final found = await _history.filter(
      FilterGroup([
        Filter('user', user, operator: FilterOperator.equals),
        Filter('block', wanted, operator: FilterOperator.equals),
      ]),
      const PageRequest(page: 1, perPage: _limit, sort: '-created'),
    );
    return found.items;
  }

  /// [block] is the planned block the run is started from; empty for none.
  Future<HistoryEntry> create(String user, String activity, RunState state, {int step = 0, String block = ''}) =>
      _history.create(
        HistoryEntry(
          id: '',
          user: user,
          activityId: activity,
          state: state,
          startedAt: DateTime.now(),
          step: step,
          blockId: block,
        ),
      );

  /// [step] is 1-based.
  Future<void> reach(String id, int step) => _history.update(id, {'step': step});

  Future<void> finish(String id) => _history.update(id, {'state': constantOf(RunState.finished)});
}

final historyApiProvider = Provider(
  (ref) => HistoryApi(ref.watch(crudFactoryProvider).of('user_activity_history', const HistoryMapper())),
);
