import 'package:ajil/core/data/crud.dart';
import 'package:ajil/core/data/mapper.dart';
import 'package:ajil/features/activities/models/activity.dart';
import 'package:ajil/features/activities/models/step.dart';
import 'package:ajil/features/planning/api/event_mapper.dart';
import 'package:ajil/features/planning/api/preparation_item_mapper.dart';
import 'package:ajil/features/planning/api/scheduled_block_mapper.dart';
import 'package:ajil/features/planning/models/block_runs.dart';
import 'package:ajil/features/planning/models/preparation.dart';
import 'package:ajil/features/planning/models/scheduled_block.dart';
import 'package:ajil/features/planning/state/preparation.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/container.dart';
import '../../support/fake_crud.dart';

const _quest = ActivityData(
  id: 'a1',
  name: 'La quête du remède',
  materials: [
    ActivityMaterial(id: 'm1', name: 'Plots', quantity: 'un par équipe', materialId: 'c1'),
    ActivityMaterial(id: 'm2', name: ' Foulards ', quantity: '4', materialId: 'c2'),
    ActivityMaterial(id: 'm3', name: 'Foulards', quantity: '2', materialId: 'c2'),
    ActivityMaterial(id: 'm4', name: '', materialId: 'c3'),
  ],
  workshops: [
    ActivityWorkshop(
      id: 'w1',
      name: 'Le marché',
      materials: [ActivityMaterial(id: 'm5', name: 'Pièces', materialId: 'c4')],
    ),
    ActivityWorkshop(
      id: 'w2',
      name: 'Le laboratoire',
      materials: [ActivityMaterial(id: 'm6', name: 'Foulards', materialId: 'c2')],
    ),
  ],
  steps: [
    ActivityStep(id: 's1', kind: StepKind.prepare, title: 'Cacher les indices'),
    ActivityStep(id: 's2', kind: StepKind.custom, title: 'La quête'),
    ActivityStep(id: 's3', kind: StepKind.prepare, actions: ['', 'Tracer le terrain']),
    ActivityStep(id: 's4', kind: StepKind.prepare),
  ],
);

String _line(PreparationItem line) => switch (line) {
  PreparationItem(kind: LineKind.setup) => '› ${line.label}',
  PreparationItem(workshop: '') => line.label,
  _ => '${line.workshop} › ${line.label}',
};

PreparationItem _ticked(String id, String label, {String block = 'b1', String workshop = ''}) =>
    PreparationItem(id: id, user: 'u1', blockId: block, kind: LineKind.material, label: label, workshop: workshop);

void main() {
  group("an activity's lines", () {
    final lines = linesOf(_quest, blockId: 'b1', user: 'u1');

    test('are its own material by name, then each workshop in order, then its set-up in order', () {
      expect(lines.map(_line), [
        'Foulards',
        'Plots',
        'Le marché › Pièces',
        'Le laboratoire › Foulards',
        '› Cacher les indices',
        '› Tracer le terrain',
      ]);
    });

    test('hold a material once per workshop, and leave out one with nothing to read', () {
      expect(lines.where((line) => line.label == 'Foulards'), hasLength(2));
      expect(lines.where((line) => line.label.isEmpty), isEmpty, reason: 'a nameless material, an empty step');
    });

    test('are for the block, with the catalogue material and the quantity first listed', () {
      final foulards = lines.first;
      expect((foulards.blockId, foulards.user, foulards.materialId, foulards.quantity), ('b1', 'u1', 'c2', '4'));
    });
  });

  group("a block's checklist", () {
    PreparationChecklist checklist(List<PreparationItem> items, {ActivityData activity = _quest}) =>
        checklistOf(activity, blockId: 'b1', user: 'u1', items: items);

    test('splits its lines into its own material, each workshop and its set-up', () {
      final lines = checklist(const []);
      expect(lines.own.map(_line), ['Foulards', 'Plots']);
      expect([for (final workshop in lines.workshops) workshop.workshop], ['Le marché', 'Le laboratoire']);
      expect(lines.setup.map(_line), ['› Cacher les indices', '› Tracer le terrain']);
    });

    test("counts the lines ticked on this block only, and not one the activity no longer has", () {
      final lines = checklist([
        _ticked('i1', 'Foulards'),
        _ticked('i2', 'Foulards', workshop: 'Le laboratoire'),
        _ticked('i3', 'Plots', block: 'b2'),
        _ticked('i4', 'Ballons'),
      ]);
      expect(lines.progress, (done: 2, total: 6));
      expect(lines.ready, isFalse);
    });

    test('is ready once every line is ticked, or when there is nothing to prepare', () {
      final all = checklist(const []);
      final ticked = [
        for (final (i, line) in all.lines.indexed)
          PreparationItem(
            id: 'i$i',
            user: 'u1',
            blockId: 'b1',
            kind: line.kind,
            label: line.label,
            workshop: line.workshop,
          ),
      ];
      expect(checklist(ticked).ready, isTrue);
      expect(
        checklist(
          const [],
          activity: const ActivityData(id: 'a2', name: 'Le loup'),
        ).ready,
        isTrue,
      );
    });

    test('ticks and unticks a line', () {
      final foulards = checklist(const []).lines.first;
      final ticked = checklist(const []).withTicked(foulards, 'i1');
      expect(ticked.isTicked(foulards), isTrue);
      expect(ticked.withTicked(foulards, null).isTicked(foulards), isFalse);
    });
  });

  test('a planned activity is done, then started, then ready or not prepared', () {
    expect(statusOf(BlockProgress.finished, ready: false), BlockStatus.finished);
    expect(statusOf(BlockProgress.started, ready: false), BlockStatus.started);
    expect(statusOf(BlockProgress.planned, ready: true), BlockStatus.ready);
    expect(statusOf(BlockProgress.planned, ready: false), BlockStatus.notPrepared);
  });

  group('a record', () {
    test('of a planned block is an activity while it points at one, and a time otherwise', () {
      const mapper = ScheduledBlockMapper();
      ScheduledBlock read(String kind, String activity) => mapper.toEntity({
        'id': 'b1',
        'user': 'u1',
        'kind': kind,
        'activity': activity,
        'label': 'b1',
        'start': backendDate(DateTime(2026, 12, 10, 18)),
        'end': backendDate(DateTime(2026, 12, 10, 19)),
      }, const FakeFiles());

      expect(read('ACTIVITY', 'a1').kind, BlockKind.activity);
      expect(read('ACTIVITY', '').kind, BlockKind.time, reason: 'its activity was deleted');
      expect(read('', 'a1').kind, BlockKind.activity, reason: 'saved before blocks had a kind');
    });

    test('of a ticked line keeps its kind', () {
      const mapper = PreparationItemMapper();
      const setup = PreparationItem(user: 'u1', blockId: 'b1', kind: LineKind.setup, label: 'Cacher les indices');
      final payload = mapper.toPayload(setup);
      expect(payload['kind'], 'SETUP');
      expect(mapper.toEntity({...payload, 'id': 'i1'}, const FakeFiles()).kind, LineKind.setup);
    });
  });

  test('a tick that fails to save is taken back', () async {
    final crud = _RefusingTicks({
      'activities': [
        {
          'id': 'a1',
          'name': 'La quête du remède',
          'expand': {
            'activities_steps_via_activity': [
              {'id': 's1', 'kind': 'PREPARE', 'title': 'Cacher les indices'},
            ],
          },
        },
      ],
    });
    final container = await signedInContainer(crud: crud);
    const planned = (blockId: 'b1', activityId: 'a1');
    container.listen(preparationChecklistProvider(planned), (_, _) {});
    final checklist = await container.read(preparationChecklistProvider(planned).future);

    final toggle = container.read(preparationChecklistProvider(planned).notifier).toggle(checklist.lines.single);
    expect(container.read(preparationChecklistProvider(planned)).value!.progress.done, 1, reason: 'shown at once');
    await expectLater(toggle, throwsStateError);

    expect(container.read(preparationChecklistProvider(planned)).value!.progress.done, 0);
  });
}

/// The fake ports, refusing every line ticked.
class _RefusingTicks extends FakeCrudFactory {
  _RefusingTicks(super.seeds);

  @override
  DataCrud<T> of<T>(String collection, EntityMapper<T> mapper) {
    final crud = super.of(collection, mapper);
    return collection == 'planned_preparation_items' ? _Refusing(crud as FakeCrud<T>) : crud;
  }
}

class _Refusing<T> extends FakeCrud<T> {
  _Refusing(FakeCrud<T> crud) : super(crud.mapper, crud.records, crud.writes);

  @override
  Future<T> create(T entity) async => throw StateError('Refused');
}
