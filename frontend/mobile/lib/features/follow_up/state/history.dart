import 'package:ajil/features/follow_up/api/history_api.dart';
import 'package:ajil/features/follow_up/models/history.dart';
import 'package:ajil/features/user/state/session.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Counts the writes to the history, so whatever shows runs — the history, the planning — reads
/// them again after each.
class RunsWrittenNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void written() => state++;
}

final runsWrittenProvider = NotifierProvider<RunsWrittenNotifier, int>(RunsWrittenNotifier.new);

/// *Historique* (C05): the user's runs, the latest first.
final historyProvider = FutureProvider.autoDispose<List<HistoryEntry>>((ref) {
  ref.watch(runsWrittenProvider);
  return ref.read(historyApiProvider).of(ref.watch(currentUserIdProvider));
});

/// Writes the history as the guided mode opens, moves and finishes, so a run left halfway can be
/// resumed at its step.
///
/// The writes of one activity run one after the other, in the order they were asked for, so the
/// step saved is the last one reached. A start or a finish asked for while another is in flight
/// is dropped, so a second tap adds no run.
class RunRecorder {
  RunRecorder(this._ref);

  final Ref _ref;

  /// The run each activity is playing on this device: the one started or resumed here.
  final _runs = <String, String>{};
  final _queues = <String, Future<void>>{};
  final _startingOrFinishing = <String>{};

  HistoryApi get _api => _ref.read(historyApiProvider);
  String get _user => _ref.read(currentUserIdProvider);

  /// Starts a run of [activityId], from the planned block [block] if it is given.
  Future<void> start(String activityId, {String block = ''}) => _once(activityId, () async {
    final run = await _api.create(_user, activityId, RunState.started, step: 1, block: block);
    _runs[activityId] = run.id;
  });

  /// Plays [entry] again from the history: the steps reached from now on are its own.
  void resume(HistoryEntry entry) => _runs[entry.activityId] = entry.id;

  /// [step] is 1-based.
  Future<void> reach(String activityId, int step) => _queued(activityId, () async {
    final run = await _runOf(activityId);
    if (run != null) await _api.reach(run, step);
  });

  /// Finishes the run played here, or else the latest one still started. With none — its start
  /// was not saved — the finished run is added on its own.
  Future<void> finish(String activityId) => _once(activityId, () async {
    final run = await _runOf(activityId);
    _runs.remove(activityId);
    if (run == null) {
      await _api.create(_user, activityId, RunState.finished);
      return;
    }
    await _api.finish(run);
  });

  Future<String?> _runOf(String activityId) async =>
      _runs[activityId] ?? (await _api.latestStarted(_user, activityId))?.id;

  Future<void> _once(String activityId, Future<void> Function() write) async {
    if (!_startingOrFinishing.add(activityId)) return;

    try {
      await _queued(activityId, write);
    } finally {
      _startingOrFinishing.remove(activityId);
    }
  }

  /// Runs [write] once the activity's earlier writes are done, whether they failed or not.
  Future<void> _queued(String activityId, Future<void> Function() write) {
    final earlier = _queues[activityId] ?? Future<void>.value();
    final next = earlier.catchError((_) {}).then((_) => write());
    _queues[activityId] = next;
    return next.whenComplete(() => _ref.read(runsWrittenProvider.notifier).written());
  }
}

final runRecorderProvider = Provider(RunRecorder.new);
