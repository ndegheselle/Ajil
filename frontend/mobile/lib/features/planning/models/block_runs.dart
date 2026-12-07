/// Where a planned activity stands, read from the runs started from its block: the history is the
/// only record of it.
library;

import 'package:ajil/features/follow_up/models/history.dart';

/// Planned and not started; started and left at a step; or done.
enum BlockProgress { planned, started, finished }

/// What the runs of one block say.
class BlockRuns {
  const BlockRuns({this.finished = false, this.resumable});

  /// Whether one of them was finished: the planned activity is done, even if it was started again.
  final bool finished;

  /// The latest run, when it is still started: the one the guided mode resumes.
  final HistoryEntry? resumable;

  BlockProgress get progress => finished
      ? BlockProgress.finished
      : resumable != null
      ? BlockProgress.started
      : BlockProgress.planned;

  /// The step the guided mode opens at, 1-based: where the run to resume was left, or the first.
  int get stepToOpen => switch (resumable?.step) {
    final step? when step > 0 => step,
    _ => 1,
  };
}

/// The runs among [runs] by the block they were started from. A run started elsewhere is left out;
/// a block with none is not in it.
Map<String, BlockRuns> blockRunsOf(Iterable<HistoryEntry> runs) {
  final byBlock = <String, List<HistoryEntry>>{};
  for (final run in runs) {
    if (run.blockId.isNotEmpty) byBlock.putIfAbsent(run.blockId, () => []).add(run);
  }

  return {for (final MapEntry(:key, :value) in byBlock.entries) key: _runsOf(value)};
}

BlockRuns _runsOf(List<HistoryEntry> runs) {
  final latest = runs.reduce((a, b) => b.startedAt.isAfter(a.startedAt) ? b : a);
  return BlockRuns(
    finished: runs.any((run) => run.state == RunState.finished),
    resumable: latest.state == RunState.started ? latest : null,
  );
}
