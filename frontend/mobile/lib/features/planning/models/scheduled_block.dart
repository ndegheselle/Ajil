/// A block on the planning: an activity picked from the catalogue, a time the user names — a
/// meal, a transition —, or a preparation — buying, gathering, printing, as its name says —, on a
/// day, from a time, for a length.
library;

import 'package:ajil/core/data/mapper.dart';
import 'package:ajil/features/planning/models/event.dart';

/// The length given to an activity whose steps say none, so it still takes room on the day. Also
/// the length offered for a time the user names.
const defaultActivityMinutes = 30;

/// Where a block starts when the user does not say: 9h.
const defaultStartMinutes = 9 * 60;

const minutesPerDay = 24 * 60;

/// The shortest length a user sets, and the step a time moves by.
const blockStepMinutes = 5;

/// What a block is. An activity block whose activity was deleted reads as a [time].
enum BlockKind { activity, time, preparation }

class ScheduledBlock implements Identified {
  const ScheduledBlock({
    required this.id,
    required this.user,
    required this.label,
    required this.start,
    required this.end,
    this.activityId,
    this.kind = BlockKind.time,
  });

  /// Empty until the backend created it.
  @override
  final String id;
  final String user;

  /// The activity it runs. Null for a block the user named, and once the activity is deleted.
  final String? activityId;

  /// Set when the block is planned, and kept: renaming the activity does not change it.
  final String label;

  /// In the device's time. The length is set when the block is planned, and kept: editing the
  /// activity's steps does not move it.
  final DateTime start;
  final DateTime end;

  final BlockKind kind;

  bool get isActivity => activityId != null;
  bool get isPreparation => kind == BlockKind.preparation;
}

/// Minutes since midnight of [moment]'s day, on the clock.
int minuteOfDay(DateTime moment) => moment.hour * 60 + moment.minute;

/// [block]'s length on the clock: across a change of time, 9h to 10h is still an hour.
int lengthOfBlock(ScheduledBlock block) {
  final startDay = dayOf(block.start);
  final endDay = dayOf(block.end);
  // UTC midnights, whose difference is whole days whatever the change of time between them.
  final days = DateTime.utc(
    endDay.year,
    endDay.month,
    endDay.day,
  ).difference(DateTime.utc(startDay.year, startDay.month, startDay.day)).inDays;
  return days * minutesPerDay + minuteOfDay(block.end) - minuteOfDay(block.start);
}

/// An activity's length on the planning: its own, or [defaultActivityMinutes] when it has none;
/// a day at most.
int lengthOf(int minutes) => minutes > 0 ? minutes.clamp(1, minutesPerDay) : defaultActivityMinutes;

/// A length the user set: on the nearest [blockStepMinutes], at least one step, a day at most.
int blockLengthOf(int minutes) {
  final snapped = (minutes / blockStepMinutes).round() * blockStepMinutes;
  return snapped.clamp(blockStepMinutes, minutesPerDay);
}

/// [start] moved so a block of [minutes] stays inside the day.
int clampStart(int start, int minutes) => start.clamp(0, minutesPerDay - minutes);

/// [day] at [minutes] past its midnight, on the clock.
DateTime _at(DateTime day, int minutes) => DateTime(day.year, day.month, day.day, 0, minutes);

/// [block] moved to [start] on [day], as long as it was, and kept inside that day.
ScheduledBlock movedTo(ScheduledBlock block, DateTime day, int start) {
  final minutes = lengthOfBlock(block).clamp(1, minutesPerDay);
  final from = clampStart(start, minutes);
  return ScheduledBlock(
    id: block.id,
    user: block.user,
    activityId: block.activityId,
    kind: block.kind,
    label: block.label,
    start: _at(day, from),
    end: _at(day, from + minutes),
  );
}

/// A block being added or changed, as its page holds it.
class BlockDraft {
  const BlockDraft({
    required this.day,
    required this.start,
    this.id = '',
    this.activityId,
    this.kind = BlockKind.time,
    this.label = '',
    this.minutes = defaultActivityMinutes,
  });

  /// The block it changes; empty for a new one.
  final String id;
  final String? activityId;
  final BlockKind kind;
  final String label;

  /// A local midnight, and minutes past it.
  final DateTime day;
  final int start;
  final int minutes;

  bool get isNew => id.isEmpty;
  bool get isActivity => activityId != null;
  bool get isPreparation => kind == BlockKind.preparation;

  BlockDraft copyWith({String? label, DateTime? day, int? start, int? minutes}) => BlockDraft(
    id: id,
    activityId: activityId,
    kind: kind,
    label: label ?? this.label,
    day: day ?? this.day,
    start: start ?? this.start,
    minutes: minutes ?? this.minutes,
  );
}

/// [block], to change it.
BlockDraft draftOf(ScheduledBlock block) => BlockDraft(
  id: block.id,
  activityId: block.activityId,
  kind: block.kind,
  label: block.label,
  day: dayOf(block.start),
  start: minuteOfDay(block.start),
  minutes: lengthOfBlock(block).clamp(1, minutesPerDay),
);

/// [draft] running the activity [activityId] instead: it takes the activity's [name], and lasts
/// its [playMinutes] — see [lengthOf] —, at the same place on the day.
BlockDraft withActivity(
  BlockDraft draft, {
  required String activityId,
  required String name,
  required int playMinutes,
}) => BlockDraft(
  id: draft.id,
  activityId: activityId,
  kind: BlockKind.activity,
  label: name,
  day: draft.day,
  start: draft.start,
  minutes: lengthOf(playMinutes),
);

/// Whether [draft] can be saved: an activity block once its activity is picked, a time or a
/// preparation once it has a name.
bool canSave(BlockDraft draft) =>
    draft.kind == BlockKind.activity ? draft.isActivity : draft.isActivity || draft.label.trim().isNotEmpty;

/// When [draft] starts once saved: kept inside its day.
DateTime startOf(BlockDraft draft) => _at(draft.day, clampStart(draft.start, draft.minutes));

/// [draft] as [user]'s block, kept inside its day.
ScheduledBlock blockOf(BlockDraft draft, String user) {
  final start = clampStart(draft.start, draft.minutes);
  return ScheduledBlock(
    id: draft.id,
    user: user,
    activityId: draft.activityId,
    kind: draft.kind,
    label: draft.label.trim(),
    start: _at(draft.day, start),
    end: _at(draft.day, start + draft.minutes),
  );
}
