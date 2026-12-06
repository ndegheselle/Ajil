import 'package:ajil/features/follow_up/api/history_api.dart';
import 'package:ajil/features/follow_up/state/history.dart';
import 'package:ajil/features/planning/models/block_runs.dart';
import 'package:ajil/features/user/state/session.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What the runs started from the block [blockId] say, read again once a run is written.
final blockRunsProvider = FutureProvider.autoDispose.family<BlockRuns, String>((ref, blockId) async {
  ref.watch(runsWrittenProvider);
  final runs = await ref.read(historyApiProvider).forBlocks(ref.watch(currentUserIdProvider), [blockId]);
  return blockRunsOf(runs)[blockId] ?? const BlockRuns();
});

/// Opens a planned activity in the guided mode.
class BlockRunner {
  const BlockRunner(this._ref);

  final Ref _ref;

  /// Resumes the run of [runs] still started, or else starts one of [activityId] from the block
  /// [blockId] — again, if it was finished. Resolves to the step to open, 1-based.
  Future<int> open({required String blockId, required String activityId, required BlockRuns runs}) async {
    final recorder = _ref.read(runRecorderProvider);
    if (runs.resumable case final run?) {
      recorder.resume(run);
      return runs.stepToOpen;
    }
    await recorder.start(activityId, block: blockId);
    return 1;
  }
}

final blockRunnerProvider = Provider(BlockRunner.new);
