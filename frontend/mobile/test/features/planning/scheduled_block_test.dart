import 'package:ajil/features/planning/models/scheduled_block.dart';
import 'package:ajil/features/planning/models/timeline.dart';
import 'package:flutter_test/flutter_test.dart';

final saturday = DateTime(2026, 11, 21);

/// A block on [saturday], from [start] for [minutes], both in minutes.
ScheduledBlock block(String id, {required int start, int minutes = 60, String? activityId = 'a1'}) => ScheduledBlock(
  id: id,
  user: 'u1',
  activityId: activityId,
  label: id,
  start: DateTime(2026, 11, 21, 0, start),
  end: DateTime(2026, 11, 21, 0, start + minutes),
);

void main() {
  test('an activity with no length takes the default one', () {
    expect(lengthOf(0), defaultActivityMinutes);
    expect(lengthOf(45), 45);
  });

  test('a length the user sets lands on five minutes, at least five, a day at most', () {
    expect(blockLengthOf(43), 45);
    expect(blockLengthOf(0), blockStepMinutes);
    expect(blockLengthOf(minutesPerDay + 60), minutesPerDay);
  });

  test("a block's length is read on the clock, across a change of time", () {
    // Clocks go back on the night of October 25, 2026, in Europe.
    final night = ScheduledBlock(
      id: 'n',
      user: 'u1',
      label: 'Veillée',
      start: DateTime(2026, 10, 24, 22),
      end: DateTime(2026, 10, 25, 1),
    );

    expect(lengthOfBlock(night), 3 * 60);
  });

  group('a block moved', () {
    test('keeps its length, on the day and at the time it is dropped', () {
      final moved = movedTo(block('game', start: 9 * 60, minutes: 45), DateTime(2026, 11, 23), 14 * 60 + 30);

      expect(moved.start, DateTime(2026, 11, 23, 14, 30));
      expect(moved.end, DateTime(2026, 11, 23, 15, 15));
      expect((moved.id, moved.label, moved.activityId), ('game', 'game', 'a1'));
    });

    test('stays inside the day it is dropped on', () {
      final moved = movedTo(block('game', start: 9 * 60, minutes: 90), saturday, 23 * 60);

      expect(moved.start, DateTime(2026, 11, 21, 22, 30));
      expect(moved.end, DateTime(2026, 11, 22));
    });
  });

  group('a draft', () {
    test('takes the activity picked, its name and its play time, at the same place', () {
      final slot = BlockDraft(id: 'b1', day: saturday, start: 10 * 60, minutes: 90, label: 'Avant');

      final picked = withActivity(slot, activityId: 'a2', name: 'Relais', playMinutes: 0);

      expect((picked.id, picked.activityId, picked.label), ('b1', 'a2', 'Relais'));
      expect((picked.day, picked.start, picked.minutes), (saturday, 10 * 60, defaultActivityMinutes));
    });

    test('of a named time is saved only with a name', () {
      expect(canSave(BlockDraft(day: saturday, start: 0, label: '  ')), isFalse);
      expect(canSave(BlockDraft(day: saturday, start: 0, label: 'Repas')), isTrue);
      expect(canSave(BlockDraft(day: saturday, start: 0, activityId: 'a1')), isTrue);
    });

    test('is saved inside its day, its name trimmed', () {
      final saved = blockOf(BlockDraft(day: saturday, start: 23 * 60, minutes: 120, label: ' Veillée '), 'u1');

      expect(saved.start, DateTime(2026, 11, 21, 22));
      expect(saved.end, DateTime(2026, 11, 22));
      expect((saved.label, saved.user, saved.activityId), ('Veillée', 'u1', null));
    });

    test('of a saved block is that block, back again', () {
      final saved = block('meal', start: 12 * 60, minutes: 75, activityId: null);

      final draft = draftOf(saved);

      expect((draft.id, draft.day, draft.start, draft.minutes), ('meal', saturday, 12 * 60, 75));
      expect(blockOf(draft, 'u1').end, saved.end);
    });
  });

  group('the timeline', () {
    test('lays blocks apart full width when they do not overlap', () {
      final slots = timelineOf([block('late', start: 600), block('early', start: 540)]);

      expect([for (final slot in slots) slot.block.id], ['early', 'late'], reason: 'by start');
      expect([for (final slot in slots) slot.lanes], [1, 1]);
    });

    test('puts overlapping ones side by side, each in the first free column', () {
      final slots = timelineOf([
        block('long', start: 540, minutes: 120),
        block('second', start: 560),
        block('third', start: 620),
      ]);

      expect([for (final slot in slots) slot.lane], [0, 1, 1]);
      expect([for (final slot in slots) slot.lanes], [2, 2, 2]);
    });

    test('judges a short block by the length it is drawn at', () {
      final slots = timelineOf([block('short', start: 540, minutes: 5), block('next', start: 550)]);

      expect([for (final slot in slots) slot.lanes], [2, 2]);
    });

    test('cuts a block running past midnight at the end of its day', () {
      final night = ScheduledBlock(
        id: 'n',
        user: 'u1',
        label: 'Nuit',
        start: DateTime(2026, 11, 21, 23),
        end: DateTime(2026, 11, 22, 7),
      );

      expect(timelineOf([night]).single.minutes, 60);
    });
  });
}
