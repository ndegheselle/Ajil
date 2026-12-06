/// A preparation block's checklist — the material of activities planned after it, to buy, gather or
/// print — and the activities it can be linked to.
library;

import 'package:ajil/core/data/mapper.dart';
import 'package:ajil/features/activities/models/activity.dart';
import 'package:ajil/features/activities/models/step.dart';
import 'package:ajil/features/planning/models/event.dart';
import 'package:ajil/features/planning/models/scheduled_block.dart';

/// How many days after a preparation starts its upcoming activities reach.
const upcomingDays = 30;

/// One line of a preparation's checklist: a material of an activity block, copied when it was
/// linked, so editing or importing the activity again changes nothing here.
class PreparationItem implements Identified {
  const PreparationItem({
    required this.user,
    required this.preparationId,
    required this.blockId,
    required this.label,
    this.id = '',
    this.quantity = '',
    this.workshop = '',
    this.materialId = '',
    this.done = false,
  });

  /// Empty until the backend created it.
  @override
  final String id;
  final String user;

  /// The preparation block whose checklist it is on.
  final String preparationId;

  /// The activity block it is for.
  final String blockId;

  /// The material's name and quantity, as they were when it was linked.
  final String label;
  final String quantity;

  /// The workshop whose material it is; empty for the activity's own.
  final String workshop;

  /// The catalogue material, kept to group the same one across activities. Empty when unknown.
  final String materialId;

  final bool done;

  PreparationItem copyWith({bool? done}) => PreparationItem(
    id: id,
    user: user,
    preparationId: preparationId,
    blockId: blockId,
    label: label,
    quantity: quantity,
    workshop: workshop,
    materialId: materialId,
    done: done ?? this.done,
  );
}

/// What makes a line one within a preparation: the block it is for, its workshop and its label.
/// The backend holds each once per preparation.
typedef LineKey = ({String block, String workshop, String label});

LineKey keyOf(PreparationItem item) => (block: item.blockId, workshop: item.workshop, label: item.label);

int _byName(String a, String b) => a.toLowerCase().compareTo(b.toLowerCase());

/// [items] in the order a checklist lists them: the activity's own material first, then each
/// workshop's, workshops by name; each by its label.
List<PreparationItem> inChecklistOrder(Iterable<PreparationItem> items) => [...items]
  ..sort((a, b) {
    if (a.workshop.isEmpty != b.workshop.isEmpty) return a.workshop.isEmpty ? -1 : 1;
    final workshop = _byName(a.workshop, b.workshop);
    return workshop != 0 ? workshop : _byName(a.label, b.label);
  });

/// The material [block] needs of [activity] — its own, then each workshop's — as lines of the
/// preparation [preparationId], not saved yet, in checklist order. Each line once; one with no
/// name is left out.
List<PreparationItem> linesOf(ActivityData activity, {required ScheduledBlock block, required String preparationId}) {
  final seen = <LineKey>{};
  PreparationItem line(ActivityMaterial material, String workshop) => PreparationItem(
    user: block.user,
    preparationId: preparationId,
    blockId: block.id,
    label: material.name.trim(),
    quantity: material.quantity.trim(),
    workshop: workshop.trim(),
    materialId: material.materialId,
  );

  return inChecklistOrder([
    for (final (workshop, materials) in [
      ('', activity.materials),
      for (final workshop in activity.workshops) (workshop.name, workshop.materials),
    ])
      for (final material in materials)
        if (line(material, workshop) case final item when item.label.isNotEmpty && seen.add(keyOf(item))) item,
  ]);
}

/// Where the upcoming activities of a preparation starting at [from] end: [upcomingDays] later,
/// at the same time on the clock.
DateTime upcomingUntil(DateTime from) =>
    DateTime(from.year, from.month, from.day + upcomingDays, from.hour, from.minute);

/// The activity blocks among [blocks] that a preparation starting at [from] is for: those starting
/// after it and before [upcomingUntil], in the order they start. Times and preparations are not.
List<ScheduledBlock> upcomingOf(DateTime from, Iterable<ScheduledBlock> blocks) {
  final until = upcomingUntil(from);
  return [
    for (final block in blocks)
      if (block.isActivity && block.start.isAfter(from) && block.start.isBefore(until)) block,
  ]..sort((a, b) => a.start.compareTo(b.start));
}

/// Whether [block] starts as or before a preparation starting at [from] does: the preparation now
/// comes too late for it. Its items stay; the checklist says so.
bool isLate(DateTime from, ScheduledBlock block) => !block.start.isAfter(from);

class WorkshopItems {
  const WorkshopItems({required this.workshop, required this.items});

  final String workshop;
  final List<PreparationItem> items;
}

/// The items of a checklist for one activity block: its own material, then each workshop's.
class ChecklistGroup {
  const ChecklistGroup({required this.block, required this.late, this.own = const [], this.workshops = const []});

  final ScheduledBlock block;

  /// See [isLate].
  final bool late;
  final List<PreparationItem> own;
  final List<WorkshopItems> workshops;
}

/// [items] — of one block, in checklist order — as its own material, then each workshop's.
({List<PreparationItem> own, List<WorkshopItems> workshops}) _split(List<PreparationItem> items) {
  final workshops = <String, List<PreparationItem>>{};
  for (final item in items.where((item) => item.workshop.isNotEmpty)) {
    workshops.putIfAbsent(item.workshop, () => []).add(item);
  }
  return (
    own: [
      for (final item in items)
        if (item.workshop.isEmpty) item,
    ],
    workshops: [for (final MapEntry(:key, :value) in workshops.entries) WorkshopItems(workshop: key, items: value)],
  );
}

/// A preparation block's checklist: its items, and the blocks they are for.
class PreparationChecklist {
  const PreparationChecklist({required this.from, this.items = const [], this.blocks = const []});

  /// When the preparation starts.
  final DateTime from;
  final List<PreparationItem> items;
  final List<ScheduledBlock> blocks;

  /// The items by activity block, in the order the blocks start. An item whose block is not among
  /// [blocks] is left out.
  List<ChecklistGroup> get groups {
    final byBlock = <String, List<PreparationItem>>{};
    for (final item in items) {
      byBlock.putIfAbsent(item.blockId, () => []).add(item);
    }

    return [
      for (final block in [...blocks]..sort((a, b) => a.start.compareTo(b.start)))
        if (byBlock[block.id] case final items?)
          if (_split(inChecklistOrder(items)) case (:final own, :final workshops))
            ChecklistGroup(block: block, late: isLate(from, block), own: own, workshops: workshops),
    ];
  }

  /// How many of the items shown are done, and how many there are.
  ({int done, int total}) get progress {
    final shown = [
      for (final group in groups) ...[...group.own, for (final workshop in group.workshops) ...workshop.items],
    ];
    return (done: shown.where((item) => item.done).length, total: shown.length);
  }

  /// The checklist with the item [id] ticked or not, as [done] says.
  PreparationChecklist withDone(String id, bool done) => PreparationChecklist(
    from: from,
    blocks: blocks,
    items: [for (final item in items) item.id == id ? item.copyWith(done: done) : item],
  );
}

/// An activity block a preparation can be linked to, with the lines it offers.
class UpcomingActivity {
  const UpcomingActivity({
    required this.block,
    this.lines = const [],
    this.linked = const {},
    this.elsewhere = const {},
  });

  final ScheduledBlock block;

  /// Its activity's material, and any line this preparation already holds that the activity no
  /// longer lists, so everything linked can be unlinked; in checklist order.
  final List<PreparationItem> lines;

  /// The lines this preparation already holds, with their item's id.
  final Map<LineKey, String> linked;

  /// For each line other preparations hold, their names.
  final Map<LineKey, List<String>> elsewhere;

  /// How many of its lines are among [selected].
  int selectedIn(Set<LineKey> selected) => lines.where((line) => selected.contains(keyOf(line))).length;

  /// How many of its lines another preparation holds.
  int get heldElsewhere => lines.where((line) => elsewhere.containsKey(keyOf(line))).length;
}

/// The activity blocks a preparation [preparationId] starting at [from] can be linked to, among
/// [blocks]: see [upcomingOf]. [activities] are the blocks' activities by id — a block whose
/// activity is missing is left out; [items] what any preparation holds of these blocks; and
/// [preparations] the preparations' names by id.
List<UpcomingActivity> upcomingActivitiesOf({
  required String preparationId,
  required DateTime from,
  required Iterable<ScheduledBlock> blocks,
  required Map<String, ActivityData> activities,
  required Iterable<PreparationItem> items,
  required Map<String, String> preparations,
}) => [
  for (final block in upcomingOf(from, blocks))
    if (activities[block.activityId] case final activity?)
      _upcoming(block, activity, preparationId, [
        for (final item in items)
          if (item.blockId == block.id) item,
      ], preparations),
];

UpcomingActivity _upcoming(
  ScheduledBlock block,
  ActivityData activity,
  String preparationId,
  List<PreparationItem> items,
  Map<String, String> preparations,
) {
  final lines = linesOf(activity, block: block, preparationId: preparationId);
  final offered = {for (final line in lines) keyOf(line)};
  final mine = [
    for (final item in items)
      if (item.preparationId == preparationId) item,
  ];
  final elsewhere = <LineKey, List<String>>{};
  for (final item in items) {
    final name = preparations[item.preparationId];
    if (item.preparationId == preparationId || name == null) continue;
    final names = elsewhere.putIfAbsent(keyOf(item), () => []);
    if (!names.contains(name)) names.add(name);
  }

  return UpcomingActivity(
    block: block,
    lines: inChecklistOrder([
      ...lines,
      for (final item in mine)
        if (!offered.contains(keyOf(item))) item,
    ]),
    linked: {for (final item in mine) keyOf(item): item.id},
    elsewhere: elsewhere,
  );
}

/// [upcoming] by the day each block starts on, days in order.
List<({DateTime day, List<UpcomingActivity> activities})> upcomingByDay(List<UpcomingActivity> upcoming) {
  final days = <DateTime, List<UpcomingActivity>>{};
  for (final activity in upcoming) {
    days.putIfAbsent(dayOf(activity.block.start), () => []).add(activity);
  }
  return [for (final MapEntry(:key, :value) in days.entries) (day: key, activities: value)];
}

/// The lines selected in the upcoming activities to begin with: those the preparation holds.
Set<LineKey> linkedLines(List<UpcomingActivity> upcoming) => {for (final activity in upcoming) ...activity.linked.keys};

/// [selected] with every one of [lines] unselected if all of them were, or selected otherwise.
Set<LineKey> toggledLines(Set<LineKey> selected, Iterable<PreparationItem> lines) {
  final keys = {for (final line in lines) keyOf(line)};
  return selected.containsAll(keys) ? selected.difference(keys) : selected.union(keys);
}

/// Whether saving [selected] would write anything: see [linkWrites].
bool changesLinks(List<UpcomingActivity> upcoming, Set<LineKey> selected) {
  final writes = linkWrites(upcoming, selected);
  return writes.create.isNotEmpty || writes.remove.isNotEmpty;
}

/// What saving a selection of [upcoming]'s lines writes: the lines selected that the preparation
/// does not hold yet, to create, and the ids of those it holds that are no longer selected, to
/// remove. Nothing outside [upcoming] is touched: a late block's items stay.
({List<PreparationItem> create, List<String> remove}) linkWrites(
  List<UpcomingActivity> upcoming,
  Set<LineKey> selected,
) => (
  create: [
    for (final activity in upcoming)
      for (final line in activity.lines)
        if (selected.contains(keyOf(line)) && !activity.linked.containsKey(keyOf(line))) line,
  ],
  remove: [
    for (final activity in upcoming)
      for (final MapEntry(:key, :value) in activity.linked.entries)
        if (!selected.contains(key)) value,
  ],
);
