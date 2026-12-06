import 'package:ajil/features/follow_up/models/history.dart';
import 'package:ajil/features/follow_up/state/history.dart';
import 'package:ajil/features/planning/models/block_runs.dart';
import 'package:ajil/features/planning/state/block_run.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/container.dart';
import '../../support/fake_crud.dart';

HistoryEntry _run(String id, RunState state, {String block = 'b1', int day = 1, int step = 0}) => HistoryEntry(
  id: id,
  user: 'u1',
  activityId: 'a1',
  state: state,
  startedAt: DateTime(2026, 12, day),
  step: step,
  blockId: block,
);

void main() {
  group('blockRunsOf', () {
    test('leaves out the runs started from no block', () {
      final runs = blockRunsOf([_run('h1', RunState.finished, block: ''), _run('h2', RunState.started)]);

      expect(runs.keys, ['b1']);
    });

    test('a block with no run is planned, and opens at the first step', () {
      const runs = BlockRuns();

      expect(runs.progress, BlockProgress.planned);
      expect(runs.stepToOpen, 1);
    });

    test('resumes the latest run when it is started, at its step', () {
      final runs = blockRunsOf([
        _run('h1', RunState.started, day: 1, step: 2),
        _run('h2', RunState.started, day: 3, step: 4),
      ])['b1']!;

      expect(runs.progress, BlockProgress.started);
      expect(runs.resumable?.id, 'h2');
      expect(runs.stepToOpen, 4);
    });

    test('a started run with no step recorded opens at the first one', () {
      final runs = blockRunsOf([_run('h1', RunState.started)])['b1']!;

      expect(runs.stepToOpen, 1);
    });

    test('an older started run is not resumed once a later one was finished', () {
      final runs = blockRunsOf([_run('h1', RunState.started, day: 1), _run('h2', RunState.finished, day: 2)])['b1']!;

      expect(runs.progress, BlockProgress.finished);
      expect(runs.resumable, isNull);
    });

    test('finished wins over a run started again after it, which is still resumed', () {
      final runs = blockRunsOf([_run('h1', RunState.finished, day: 1), _run('h2', RunState.started, day: 2)])['b1']!;

      expect(runs.progress, BlockProgress.finished);
      expect(runs.resumable?.id, 'h2');
    });
  });

  group('BlockRunner', () {
    test('starts a run linked to the block when there is none to resume', () async {
      final crud = FakeCrudFactory();
      final container = await signedInContainer(crud: crud);

      final step = await container
          .read(blockRunnerProvider)
          .open(blockId: 'b1', activityId: 'a1', runs: const BlockRuns());

      expect(step, 1);
      final run = crud.records['user_activity_history']!.single;
      expect(run, containsPair('block', 'b1'));
      expect(run, containsPair('state', 'STARTED'));
    });

    test('resumes the started run rather than adding one, and later steps are its own', () async {
      final crud = FakeCrudFactory({
        'user_activity_history': [
          {'id': 'h1', 'user': 'u1', 'activity': 'a1', 'state': 'STARTED', 'step': 3, 'block': 'b1'},
        ],
      });
      final container = await signedInContainer(crud: crud);

      final step = await container
          .read(blockRunnerProvider)
          .open(
            blockId: 'b1',
            activityId: 'a1',
            runs: BlockRuns(resumable: _run('h1', RunState.started, step: 3)),
          );
      await container.read(runRecorderProvider).reach('a1', 4);

      expect(step, 3);
      expect(crud.writes['user_activity_history'], ['update h1']);
      expect(crud.records['user_activity_history']!.single, containsPair('step', 4));
    });

    test('starts a new run of a finished block', () async {
      final crud = FakeCrudFactory({
        'user_activity_history': [
          {'id': 'h1', 'user': 'u1', 'activity': 'a1', 'state': 'FINISHED', 'block': 'b1'},
        ],
      });
      final container = await signedInContainer(crud: crud);

      await container
          .read(blockRunnerProvider)
          .open(blockId: 'b1', activityId: 'a1', runs: const BlockRuns(finished: true));

      expect(crud.records['user_activity_history'], hasLength(2));
    });
  });

  test('a block reads its runs again once one is written', () async {
    final crud = FakeCrudFactory();
    final container = await signedInContainer(crud: crud);
    final sub = container.listen(blockRunsProvider('b1'), (_, _) {});
    addTearDown(sub.close);

    expect((await container.read(blockRunsProvider('b1').future)).progress, BlockProgress.planned);

    await container.read(runRecorderProvider).start('a1', block: 'b1');

    expect((await container.read(blockRunsProvider('b1').future)).progress, BlockProgress.started);
  });
}
