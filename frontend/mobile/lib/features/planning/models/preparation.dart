/// The preparation of a planned activity — the material to buy, gather or print, and the set-up to
/// do before the children arrive —, ticked off on its block, and where the block stands: not
/// prepared, ready, started or done.
library;

import 'package:ajil/core/data/mapper.dart';
import 'package:ajil/features/activities/models/activity.dart';
import 'package:ajil/features/activities/models/step.dart';
import 'package:ajil/features/planning/models/block_runs.dart';

/// What a line of the checklist is: a material, or a step preparing the game.
enum LineKind { material, setup }

/// One line of an activity block's checklist. The lines are read from the activity each time; an
/// item the backend holds is a line ticked on the block, with what the line said when it was.
class PreparationItem implements Identified {
  const PreparationItem({
    required this.user,
    required this.blockId,
    required this.kind,
    required this.label,
    this.id = '',
    this.quantity = '',
    this.workshop = '',
    this.materialId = '',
  });

  /// Empty until the backend created it.
  @override
  final String id;
  final String user;

  /// The activity block it is ticked on.
  final String blockId;

  final LineKind kind;

  /// The material's name, or the step's title.
  final String label;

  /// The material's; empty for a step.
  final String quantity;

  /// The workshop whose material it is; empty for the activity's own, and for a step.
  final String workshop;

  /// The catalogue material. Empty when unknown, and for a step.
  final String materialId;
}

/// What makes a line one within a block: its kind, its workshop and its label. The backend holds
/// each once per block.
typedef LineKey = ({LineKind kind, String workshop, String label});

LineKey keyOf(PreparationItem item) => (kind: item.kind, workshop: item.workshop, label: item.label);

int _byName(String a, String b) => a.toLowerCase().compareTo(b.toLowerCase());

/// What a step preparing the game is called on the checklist: its title, or else its first action.
String _setupLabel(ActivityStep step) => switch (step.title.trim()) {
  '' => step.actions.map((action) => action.trim()).firstWhere((action) => action.isNotEmpty, orElse: () => ''),
  final title => title,
};

/// The lines [activity] puts on the checklist of the block [blockId] of [user], not ticked: its own
/// material, then each workshop's, workshops in their order and each by name; then its steps
/// preparing the game, in their order. Each line once; one with nothing to read is left out.
List<PreparationItem> linesOf(ActivityData activity, {required String blockId, required String user}) {
  final seen = <LineKey>{};
  PreparationItem material(ActivityMaterial material, String workshop) => PreparationItem(
    user: user,
    blockId: blockId,
    kind: LineKind.material,
    label: material.name.trim(),
    quantity: material.quantity.trim(),
    workshop: workshop.trim(),
    materialId: material.materialId,
  );
  bool kept(PreparationItem line) => line.label.isNotEmpty && seen.add(keyOf(line));

  return [
    for (final (workshop, materials) in [
      ('', activity.materials),
      for (final workshop in activity.workshops) (workshop.name, workshop.materials),
    ])
      ...[
        for (final item in materials)
          if (material(item, workshop) case final line when kept(line)) line,
      ]..sort((a, b) => _byName(a.label, b.label)),
    for (final step in activity.steps)
      if (step.kind == StepKind.prepare)
        if (PreparationItem(user: user, blockId: blockId, kind: LineKind.setup, label: _setupLabel(step))
            case final line when kept(line))
          line,
  ];
}

class WorkshopLines {
  const WorkshopLines({required this.workshop, required this.lines});

  final String workshop;
  final List<PreparationItem> lines;
}

/// An activity block's checklist: the lines its activity puts on it, and those ticked.
class PreparationChecklist {
  const PreparationChecklist({this.lines = const [], this.ticked = const {}});

  /// See [linesOf].
  final List<PreparationItem> lines;

  /// The id of the item ticking each line. A line the activity no longer has may be among them;
  /// it shows nowhere and counts for nothing.
  final Map<LineKey, String> ticked;

  bool isTicked(PreparationItem line) => ticked.containsKey(keyOf(line));

  /// The activity's own material.
  List<PreparationItem> get own => [
    for (final line in lines)
      if (line.kind == LineKind.material && line.workshop.isEmpty) line,
  ];

  /// Each workshop's material, workshops in their order.
  List<WorkshopLines> get workshops {
    final byWorkshop = <String, List<PreparationItem>>{};
    for (final line in lines) {
      if (line.kind == LineKind.material && line.workshop.isNotEmpty) {
        byWorkshop.putIfAbsent(line.workshop, () => []).add(line);
      }
    }
    return [for (final MapEntry(:key, :value) in byWorkshop.entries) WorkshopLines(workshop: key, lines: value)];
  }

  /// The steps preparing the game.
  List<PreparationItem> get setup => [
    for (final line in lines)
      if (line.kind == LineKind.setup) line,
  ];

  /// How many of the lines are ticked, and how many there are.
  ({int done, int total}) get progress => (done: lines.where(isTicked).length, total: lines.length);

  /// Every line ticked: the activity is ready. One with nothing to prepare always is.
  bool get ready => lines.every(isTicked);

  /// The checklist with [line] ticked by the item [id], or no longer ticked when [id] is null.
  PreparationChecklist withTicked(PreparationItem line, String? id) => PreparationChecklist(
    lines: lines,
    ticked: {
      for (final MapEntry(:key, :value) in ticked.entries)
        if (key != keyOf(line)) key: value,
      keyOf(line): ?id,
    },
  );
}

/// [activity]'s checklist on the block [blockId] of [user], given the [items] the user ticked on
/// it — those of another block are left out.
PreparationChecklist checklistOf(
  ActivityData activity, {
  required String blockId,
  required String user,
  required Iterable<PreparationItem> items,
}) => PreparationChecklist(
  lines: linesOf(activity, blockId: blockId, user: user),
  ticked: {
    for (final item in items)
      if (item.blockId == blockId) keyOf(item): item.id,
  },
);

/// Where a planned activity stands, on the planning.
enum BlockStatus { notPrepared, ready, started, finished }

/// What its runs say first — done, then started —; until one is started, whether it is [ready].
BlockStatus statusOf(BlockProgress progress, {required bool ready}) => switch (progress) {
  BlockProgress.finished => BlockStatus.finished,
  BlockProgress.started => BlockStatus.started,
  BlockProgress.planned => ready ? BlockStatus.ready : BlockStatus.notPrepared,
};
