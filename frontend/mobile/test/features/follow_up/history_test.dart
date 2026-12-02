import 'package:ajil/features/follow_up/models/history.dart';
import 'package:ajil/features/follow_up/state/history.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/container.dart';
import '../../support/fake_crud.dart';

void main() {
  test('every start of an activity adds a run, even when one was started before', () async {
    final crud = FakeCrudFactory({
      'user_activity_history': [
        {'id': 'h1', 'user': 'u1', 'activity': 'a1', 'state': 'FINISHED', 'created': '2026-12-01 09:00:00.000Z'},
      ],
    });
    final container = await signedInContainer(crud: crud);

    await container.read(runRecorderProvider).start('a1');

    final records = crud.records['user_activity_history']!;
    expect(records, hasLength(2));
    expect(records.last, containsPair('state', 'STARTED'));
    expect(records.last, containsPair('step', 1));
  });

  test('finishing sets the started run to finished rather than adding one', () async {
    final crud = FakeCrudFactory({
      'user_activity_history': [
        {'id': 'h1', 'user': 'u1', 'activity': 'a1', 'state': 'STARTED', 'created': '2026-12-01 09:00:00.000Z'},
      ],
    });
    final container = await signedInContainer(crud: crud);

    await container.read(runRecorderProvider).finish('a1');

    expect(crud.writes['user_activity_history'], ['update h1']);
    expect(crud.records['user_activity_history']!.single, containsPair('state', 'FINISHED'));
  });

  test('finishing with no started run adds a finished one', () async {
    final crud = FakeCrudFactory({
      'user_activity_history': [
        {'id': 'h1', 'user': 'u1', 'activity': 'a2', 'state': 'STARTED', 'created': '2026-12-01 09:00:00.000Z'},
      ],
    });
    final container = await signedInContainer(crud: crud);

    await container.read(runRecorderProvider).finish('a1');

    final records = crud.records['user_activity_history']!;
    expect(records, hasLength(2));
    expect(records.last, containsPair('activity', 'a1'));
    expect(records.last, containsPair('state', 'FINISHED'));
  });

  test('a second tap while the first start is in flight adds no second run', () async {
    final crud = FakeCrudFactory();
    final container = await signedInContainer(crud: crud);

    final recorder = container.read(runRecorderProvider);
    await Future.wait([recorder.start('a1'), recorder.start('a1')]);

    expect(crud.records['user_activity_history'], hasLength(1));
  });

  test('the step reached is saved on the run started on this device', () async {
    final crud = FakeCrudFactory();
    final container = await signedInContainer(crud: crud);
    final recorder = container.read(runRecorderProvider);

    await recorder.start('a1');
    await recorder.reach('a1', 3);

    expect(crud.records['user_activity_history']!.single, containsPair('step', 3));
  });

  test('steps reached in quick succession save the last one', () async {
    final crud = FakeCrudFactory();
    final container = await signedInContainer(crud: crud);
    final recorder = container.read(runRecorderProvider);
    await recorder.start('a1');

    await Future.wait([recorder.reach('a1', 2), recorder.reach('a1', 3), recorder.reach('a1', 4)]);

    expect(crud.records['user_activity_history']!.single, containsPair('step', 4));
  });

  test('a run resumed from the history takes the steps, not a later run of the same activity', () async {
    final crud = FakeCrudFactory({
      'user_activity_history': [
        {
          'id': 'h2',
          'user': 'u1',
          'activity': 'a1',
          'state': 'STARTED',
          'step': 1,
          'created': '2026-12-02 09:00:00.000Z',
        },
        {
          'id': 'h1',
          'user': 'u1',
          'activity': 'a1',
          'state': 'STARTED',
          'step': 2,
          'created': '2026-12-01 09:00:00.000Z',
        },
      ],
    });
    final container = await signedInContainer(crud: crud);
    final recorder = container.read(runRecorderProvider);

    recorder.resume(
      HistoryEntry(id: 'h1', user: 'u1', activityId: 'a1', state: RunState.started, startedAt: DateTime(2026), step: 2),
    );
    await recorder.reach('a1', 3);
    await recorder.finish('a1');

    expect(crud.writes['user_activity_history'], ['update h1', 'update h1']);
    expect(crud.records['user_activity_history']!.last, containsPair('state', 'FINISHED'));
  });
}
