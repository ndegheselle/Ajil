import 'package:ajil/core/data/crud.dart';
import 'package:ajil/core/data/mapper.dart';
import 'package:ajil/features/activities/models/activity.dart';
import 'package:ajil/features/activities/models/step.dart';
import 'package:ajil/features/planning/api/event_mapper.dart';
import 'package:ajil/features/planning/api/scheduled_block_mapper.dart';
import 'package:ajil/features/planning/models/preparation.dart';
import 'package:ajil/features/planning/models/scheduled_block.dart';
import 'package:ajil/features/planning/state/preparation.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/container.dart';
import '../../support/fake_crud.dart';

final _thursday = DateTime(2026, 12, 10, 18);

ScheduledBlock _block(String id, DateTime start, {String? activity = 'a1', BlockKind? kind}) => ScheduledBlock(
  id: id,
  user: 'u1',
  label: id,
  start: start,
  end: start.add(const Duration(hours: 1)),
  activityId: activity,
  kind: kind ?? (activity == null ? BlockKind.time : BlockKind.activity),
);

PreparationItem _item(
  String id, {
  String preparation = 'p1',
  String block = 'b1',
  String label = 'Foulards',
  String workshop = '',
  bool done = false,
}) => PreparationItem(
  id: id,
  user: 'u1',
  preparationId: preparation,
  blockId: block,
  label: label,
  workshop: workshop,
  done: done,
);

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
);

String _line(PreparationItem item) => item.workshop.isEmpty ? item.label : '${item.workshop} › ${item.label}';

void main() {
  group("an activity's lines", () {
    final lines = linesOf(_quest, block: _block('b1', _thursday), preparationId: 'p1');

    test('are its own material, then each workshop by name, each by label', () {
      expect(lines.map(_line), ['Foulards', 'Plots', 'Le laboratoire › Foulards', 'Le marché › Pièces']);
    });

    test('hold a material once per workshop, and leave out one with no name', () {
      expect(lines.where((line) => line.label == 'Foulards'), hasLength(2), reason: 'its own, and the laboratory');
      expect(lines.first.quantity, '4', reason: 'the first one listed, trimmed');
    });

    test('are copied for the block and the preparation, with the catalogue material', () {
      final line = lines.first;
      expect((line.user, line.blockId, line.preparationId, line.materialId, line.id), ('u1', 'b1', 'p1', 'c2', ''));
    });
  });

  group('the activities ahead of a preparation', () {
    test('are the activity blocks starting after it and less than 30 days later, in order', () {
      final blocks = [
        _block('in a month', DateTime(2027, 1, 9, 17, 59)),
        _block('saturday', DateTime(2026, 12, 12, 14)),
        _block('as it starts', _thursday),
        _block('the same evening', DateTime(2026, 12, 10, 19)),
        _block('a named time', DateTime(2026, 12, 11, 12), activity: null),
        _block('a preparation', DateTime(2026, 12, 11, 9), activity: null, kind: BlockKind.preparation),
        _block('30 days on', DateTime(2027, 1, 9, 18)),
        _block('before it', DateTime(2026, 12, 9, 10)),
      ];

      expect(upcomingOf(_thursday, blocks).map((block) => block.id), ['the same evening', 'saturday', 'in a month']);
    });

    test('offer every line it holds — and the ones the activity no longer lists — and say what others hold', () {
      final upcoming = upcomingActivitiesOf(
        preparationId: 'p1',
        from: _thursday,
        blocks: [
          _block('b1', DateTime(2026, 12, 12, 14)),
          _block('deleted activity', DateTime(2026, 12, 13, 14), activity: 'gone'),
        ],
        activities: {'a1': _quest},
        items: [
          _item('i1', label: 'Plots'),
          _item('i2', label: 'Ballons', workshop: 'Le marché'),
          _item('i3', preparation: 'p2', label: 'Plots'),
          _item('i4', preparation: 'p3', label: 'Plots'),
          _item('i5', preparation: 'p2', block: 'other', label: 'Foulards'),
        ],
        preparations: {'p2': 'Courses', 'p3': 'Sac'},
      );

      final quest = upcoming.single;
      expect(quest.block.id, 'b1', reason: 'a block whose activity cannot be read is left out');
      expect(quest.lines.map(_line), [
        'Foulards',
        'Plots',
        'Le laboratoire › Foulards',
        'Le marché › Ballons',
        'Le marché › Pièces',
      ]);
      expect(quest.linked.values, ['i1', 'i2']);
      expect(quest.elsewhere, {
        (block: 'b1', workshop: '', label: 'Plots'): ['Courses', 'Sac'],
      });
      expect(quest.heldElsewhere, 1);
    });

    test('are listed by the day they start on', () {
      final upcoming = [
        UpcomingActivity(block: _block('saturday morning', DateTime(2026, 12, 12, 9))),
        UpcomingActivity(block: _block('saturday evening', DateTime(2026, 12, 12, 20))),
        UpcomingActivity(block: _block('sunday', DateTime(2026, 12, 13, 10))),
      ];

      expect(
        [for (final day in upcomingByDay(upcoming)) (day.day, day.activities.length)],
        [(DateTime(2026, 12, 12), 2), (DateTime(2026, 12, 13), 1)],
      );
    });
  });

  group('selecting lines', () {
    final quest = UpcomingActivity(
      block: _block('b1', DateTime(2026, 12, 12, 14)),
      lines: [
        _item('', label: 'Foulards'),
        _item('i1', label: 'Plots'),
        _item('i2', label: 'Pièces'),
      ],
      linked: {(block: 'b1', workshop: '', label: 'Plots'): 'i1', (block: 'b1', workshop: '', label: 'Pièces'): 'i2'},
    );
    LineKey key(String label) => (block: 'b1', workshop: '', label: label);

    test('starts from what the preparation holds', () {
      expect(linkedLines([quest]), {key('Plots'), key('Pièces')});
    });

    test("ticks every line of an activity unless all are, which unticks them", () {
      final all = toggledLines({key('Plots')}, quest.lines);
      expect(all, {key('Foulards'), key('Plots'), key('Pièces')});
      expect(toggledLines(all, quest.lines), isEmpty);
    });

    test('creates the lines newly ticked and removes the ones unticked, and nothing else', () {
      final writes = linkWrites([quest], {key('Foulards'), key('Plots'), key('Elsewhere')});

      expect(writes.create.map((line) => line.label), ['Foulards']);
      expect(writes.remove, ['i2']);
      expect(changesLinks([quest], linkedLines([quest])), isFalse, reason: 'nothing changed: nothing to save');
    });
  });

  group("a preparation's checklist", () {
    final checklist = PreparationChecklist(
      from: _thursday,
      blocks: [_block('sunday', DateTime(2026, 12, 13, 10)), _block('wednesday', DateTime(2026, 12, 9, 10))],
      items: [
        _item('i1', block: 'sunday', label: 'Plots', done: true),
        _item('i2', block: 'sunday', label: 'Pièces', workshop: 'Le marché'),
        _item('i3', block: 'sunday', label: 'Foulards'),
        _item('i4', block: 'wednesday', label: 'Cartes'),
        _item('i5', block: 'deleted', label: 'Ballons'),
      ],
    );

    test('groups the items by block, in the order the blocks start, its own material before the workshops', () {
      final groups = checklist.groups;

      expect(groups.map((group) => group.block.id), ['wednesday', 'sunday']);
      expect(groups.last.own.map((item) => item.label), ['Foulards', 'Plots']);
      expect(groups.last.workshops.single.workshop, 'Le marché');
    });

    test('says when a block starts before the preparation', () {
      expect([for (final group in checklist.groups) group.late], [true, false]);
    });

    test('counts the items it shows, done or not', () {
      expect(checklist.progress, (done: 1, total: 4), reason: 'an item whose block is gone is not shown');
      expect(checklist.withDone('i3', true).progress, (done: 2, total: 4));
    });
  });

  group('a planned block', () {
    test('is a preparation by its kind, an activity while it points at one, and a time otherwise', () {
      const mapper = ScheduledBlockMapper();
      ScheduledBlock read(String kind, String activity) => mapper.toEntity({
        'id': 'b',
        'user': 'u1',
        'kind': kind,
        'activity': activity,
        'label': 'Bloc',
        'start': backendDate(_thursday),
        'end': backendDate(_thursday.add(const Duration(hours: 1))),
      }, const FakeFiles());

      expect(read('PREPARATION', '').kind, BlockKind.preparation);
      expect(read('ACTIVITY', 'a1').kind, BlockKind.activity);
      expect(read('ACTIVITY', '').kind, BlockKind.time, reason: 'its activity was deleted');
      expect(read('', 'a1').kind, BlockKind.activity, reason: 'saved before blocks had a kind');
      expect(mapper.toPayload(read('PREPARATION', ''))['kind'], 'PREPARATION');
    });
  });

  test('a tick that fails to save is taken back', () async {
    final crud = _RefusingUpdates({
      'planned_blocks': [
        {
          'id': 'b1',
          'user': 'u1',
          'kind': 'ACTIVITY',
          'activity': 'a1',
          'label': 'La quête',
          'start': backendDate(DateTime(2026, 12, 12, 14)),
          'end': backendDate(DateTime(2026, 12, 12, 15)),
        },
      ],
      'planned_preparation_items': [
        {'id': 'i1', 'user': 'u1', 'preparation': 'p1', 'block': 'b1', 'label': 'Foulards', 'done': false},
      ],
    });
    final container = await signedInContainer(crud: crud);
    final preparation = (id: 'p1', start: _thursday);
    container.listen(preparationChecklistProvider(preparation), (_, _) {});
    final checklist = await container.read(preparationChecklistProvider(preparation).future);

    final toggle = container.read(preparationChecklistProvider(preparation).notifier).toggle(checklist.items.single);
    expect(container.read(preparationChecklistProvider(preparation)).value!.progress.done, 1, reason: 'shown at once');
    await expectLater(toggle, throwsStateError);

    expect(container.read(preparationChecklistProvider(preparation)).value!.progress.done, 0);
  });
}

/// The fake ports, refusing every update of a preparation's items.
class _RefusingUpdates extends FakeCrudFactory {
  _RefusingUpdates(super.seeds);

  @override
  DataCrud<T> of<T>(String collection, EntityMapper<T> mapper) {
    final crud = super.of(collection, mapper);
    return collection == 'planned_preparation_items' ? _Refusing(crud as FakeCrud<T>) : crud;
  }
}

class _Refusing<T> extends FakeCrud<T> {
  _Refusing(FakeCrud<T> crud) : super(crud.mapper, crud.records, crud.writes);

  @override
  Future<T> update(String id, Payload changes) async => throw StateError('Refused');
}
