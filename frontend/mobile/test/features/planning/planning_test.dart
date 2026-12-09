import 'package:ajil/core/data/crud.dart';
import 'package:ajil/core/data/mapper.dart';
import 'package:ajil/features/planning/api/event_mapper.dart';
import 'package:ajil/features/planning/models/calendar.dart';
import 'package:ajil/features/planning/models/scheduled_block.dart';
import 'package:ajil/features/planning/state/block_editor.dart';
import 'package:ajil/features/planning/state/planning.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/container.dart';
import '../../support/fake_crud.dart';

Payload eventRecord(String id, DateTime start, DateTime end, {String owner = 'u1'}) => {
  'id': id,
  'owner': owner,
  'name': id,
  'start': backendDate(start),
  'end': backendDate(end),
};

Payload blockRecord(
  String id,
  DateTime start,
  DateTime end, {
  String user = 'u1',
  String activity = 'a1',
  String label = 'La quête',
}) => {
  'id': id,
  'user': user,
  'activity': activity,
  'label': label,
  'start': backendDate(start),
  'end': backendDate(end),
};

final november = Period(DateTime(2026, 11), DateTime(2026, 12));

void main() {
  test("the planning reads the user's events of the period shown, and no one else's", () async {
    final crud = FakeCrudFactory({
      'events': [
        eventRecord('too early', DateTime(2026, 10, 31, 10), DateTime(2026, 10, 31, 12)),
        eventRecord('spills in', DateTime(2026, 10, 31, 18), DateTime(2026, 11, 1, 12)),
        eventRecord('ends as it starts', DateTime(2026, 10, 31, 10), DateTime(2026, 11)),
        eventRecord('saturday', DateTime(2026, 11, 21, 9, 30), DateTime(2026, 11, 21, 17, 30)),
        eventRecord('too late', DateTime(2026, 12, 1, 10), DateTime(2026, 12, 1, 12)),
        eventRecord('not mine', DateTime(2026, 11, 21, 10), DateTime(2026, 11, 21, 12), owner: 'u2'),
      ],
    });
    final container = await signedInContainer(crud: crud);

    final items = await container.read(periodItemsProvider(november).future);

    expect([for (final event in items.events) event.id], ['spills in', 'saturday']);
  });

  test("the planning reads the user's blocks with the label they were saved with", () async {
    final crud = FakeCrudFactory({
      'planned_blocks': [
        blockRecord('game', DateTime(2026, 11, 18, 9), DateTime(2026, 11, 18, 10), label: 'Ancien nom'),
        blockRecord('meal', DateTime(2026, 11, 18, 12), DateTime(2026, 11, 18, 13), activity: '', label: 'Repas'),
        blockRecord('not mine', DateTime(2026, 11, 18, 9), DateTime(2026, 11, 18, 10), user: 'u2'),
      ],
    });
    final container = await signedInContainer(crud: crud);

    final items = await container.read(periodItemsProvider(november).future);

    expect(
      [for (final block in items.blocks) (block.label, block.activityId)],
      [('Ancien nom', 'a1'), ('Repas', null)],
    );
  });

  test('another mode keeps the day chosen, and the number of days between two and seven', () async {
    final container = await signedInContainer();
    final calendar = container.read(calendarProvider.notifier)..select(DateTime(2026, 11, 18, 15));

    calendar.showDays(9);

    final view = container.read(calendarProvider);
    expect((view.mode, view.day, view.dayCount), (CalendarMode.days, DateTime(2026, 11, 18), maxDayCount));
  });

  test('a date is written in UTC and read back in the device time', () {
    final moment = DateTime(2026, 11, 21, 9, 30);

    expect(backendDate(moment), endsWith('Z'));
    expect(localDate(backendDate(moment)), moment);
  });

  group('a block', () {
    test('picked for a slot is saved there, then picking stops on its day', () async {
      final crud = FakeCrudFactory();
      final container = await signedInContainer(crud: crud);
      final slot = BlockDraft(day: DateTime(2026, 12, 5), start: 10 * 60);
      container.read(pickingProvider.notifier).start(slot);
      final draft = withActivity(slot, activityId: 'a1', name: 'Relais', playMinutes: 45);

      await container.read(blockEditorProvider).save(draft);

      final record = crud.records['planned_blocks']!.single;
      expect((record['user'], record['activity'], record['label']), ('u1', 'a1', 'Relais'));
      expect(record['start'], backendDate(DateTime(2026, 12, 5, 10)));
      expect(record['end'], backendDate(DateTime(2026, 12, 5, 10, 45)));
      expect(container.read(pickingProvider), isNull);
      expect(container.read(calendarProvider).day, DateTime(2026, 12, 5));
      expect(container.read(justAddedProvider)?.start, DateTime(2026, 12, 5, 10), reason: 'the hours scroll to it');
    });

    test('just added is forgotten once the planning shows by another mode', () async {
      final container = await signedInContainer(crud: FakeCrudFactory());
      container.listen(justAddedProvider, (_, _) {});
      await container.read(blockEditorProvider).save(BlockDraft(day: DateTime(2026, 12, 5), start: 0, label: 'Repas'));

      container.read(calendarProvider.notifier).show(CalendarMode.month);

      expect(container.read(justAddedProvider), isNull);
    });

    test('changed is written over the one it was read from, its user untouched', () async {
      final crud = FakeCrudFactory({
        'planned_blocks': [blockRecord('b1', DateTime(2026, 11, 18, 9), DateTime(2026, 11, 18, 10))],
      });
      final container = await signedInContainer(crud: crud);
      final [saved] = (await container.read(periodItemsProvider(november).future)).blocks;

      await container.read(blockEditorProvider).save(draftOf(saved).copyWith(start: 14 * 60, minutes: 30));

      final record = crud.records['planned_blocks']!.single;
      expect(crud.writes['planned_blocks'], ['update b1']);
      expect(record['start'], backendDate(DateTime(2026, 11, 18, 14)));
      expect(record['end'], backendDate(DateTime(2026, 11, 18, 14, 30)));
      expect(record['user'], 'u1');
      expect(container.read(justAddedProvider), isNull, reason: 'the hours stay where they are');
    });

    test('moved keeps its length on the day it lands on', () async {
      final crud = FakeCrudFactory({
        'planned_blocks': [blockRecord('b1', DateTime(2026, 11, 18, 9), DateTime(2026, 11, 18, 10, 15))],
      });
      final container = await signedInContainer(crud: crud);
      final [saved] = (await container.read(periodItemsProvider(november).future)).blocks;

      await container.read(blockEditorProvider).move(saved, DateTime(2026, 11, 20), 16 * 60);

      final record = crud.records['planned_blocks']!.single;
      expect(record['start'], backendDate(DateTime(2026, 11, 20, 16)));
      expect(record['end'], backendDate(DateTime(2026, 11, 20, 17, 15)));
    });

    test('picked in the catalogue goes back to its page with it, as the page was left, unsaved', () async {
      final crud = FakeCrudFactory();
      final container = await signedInContainer(crud: crud);
      final left = BlockDraft(day: DateTime(2026, 12, 5), start: 10 * 60, kind: BlockKind.activity);
      container.read(pickingProvider.notifier).start(left);

      container.read(pickingProvider.notifier).pick(activityId: 'a1', name: 'Relais', playMinutes: 45);

      final (:draft, :editing) = container.read(openBlockProvider)!;
      expect(
        (draft.activityId, draft.label, draft.day, draft.start, draft.minutes),
        ('a1', 'Relais', DateTime(2026, 12, 5), 10 * 60, 45),
      );
      expect(editing, isTrue, reason: 'its fields still being changed');
      expect(container.read(pickingProvider), isNull, reason: 'picking done');
      expect(crud.records['planned_blocks'] ?? const [], isEmpty, reason: 'saved from its page only');
    });

    test('opens to read once saved, and with its fields to change while new', () async {
      final container = await signedInContainer();
      final open = container.read(openBlockProvider.notifier);
      final slot = BlockDraft(day: DateTime(2026, 12, 5), start: 10 * 60);

      open.open(slot);
      expect(container.read(openBlockProvider)?.editing, isTrue, reason: 'new');

      open.open(BlockDraft(id: 'b1', day: slot.day, start: slot.start));
      expect(container.read(openBlockProvider)?.editing, isFalse, reason: 'saved');
    });

    test('left for the catalogue and not picked opens again as it was left', () async {
      final container = await signedInContainer();
      final left = BlockDraft(day: DateTime(2026, 12, 5), start: 10 * 60, kind: BlockKind.activity);
      container.read(pickingProvider.notifier).start(left);

      container.read(pickingProvider.notifier).cancel();

      expect(container.read(openBlockProvider)?.draft, same(left));
    });

    test('that could not be saved changes nothing', () async {
      final container = await signedInContainer(crud: _FailingCrudFactory());
      final draft = BlockDraft(day: DateTime(2026, 12, 5), start: 10 * 60, activityId: 'a1', kind: BlockKind.activity);
      final before = container.read(calendarProvider).day;

      await expectLater(container.read(blockEditorProvider).save(draft), throwsStateError);

      expect(container.read(calendarProvider).day, before);
      expect(container.read(justAddedProvider), isNull);
    });
  });
}

/// The backend refusing every creation.
class _FailingCrudFactory extends FakeCrudFactory {
  @override
  DataCrud<T> of<T>(String collection, EntityMapper<T> mapper) =>
      _FailingCrud<T>(mapper, records.putIfAbsent(collection, () => []), writes.putIfAbsent(collection, () => []));
}

class _FailingCrud<T> extends FakeCrud<T> {
  _FailingCrud(super.mapper, super.records, super.writes);

  @override
  Future<T> create(T entity) async => throw StateError('Backend down');
}
