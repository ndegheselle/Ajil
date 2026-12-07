import 'package:ajil/features/activities/api/activities_api.dart';
import 'package:ajil/features/activities/models/activity.dart';
import 'package:ajil/features/planning/api/preparation_items_api.dart';
import 'package:ajil/features/planning/api/scheduled_blocks_api.dart';
import 'package:ajil/features/planning/models/preparation.dart';
import 'package:ajil/features/planning/models/scheduled_block.dart';
import 'package:ajil/features/user/state/session.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A saved preparation block, as its checklist and its upcoming activities are read for: its id,
/// and when it starts. Moving it reads them again.
typedef PreparationRef = ({String id, DateTime start});

PreparationRef preparationRefOf(ScheduledBlock block) => (id: block.id, start: block.start);

/// A preparation block's checklist. Ticking an item shows at once, and goes back if saving fails.
class PreparationChecklistNotifier extends AsyncNotifier<PreparationChecklist> {
  PreparationChecklistNotifier(this.preparation);

  final PreparationRef preparation;

  @override
  Future<PreparationChecklist> build() async {
    final user = ref.watch(currentUserIdProvider);
    final items = await ref.read(preparationItemsApiProvider).of(user, preparation.id);
    final blocks = await ref.read(scheduledBlocksApiProvider).byIds(user, [for (final item in items) item.blockId]);
    return PreparationChecklist(from: preparation.start, items: items, blocks: blocks);
  }

  Future<void> toggle(PreparationItem item) async {
    final checklist = state.value;
    if (checklist == null) return;

    state = AsyncData(checklist.withDone(item.id, !item.done));
    try {
      await ref.read(preparationItemsApiProvider).setDone(item.id, !item.done);
    } catch (_) {
      if (state.value case final current?) state = AsyncData(current.withDone(item.id, item.done));
      rethrow;
    }
  }
}

final preparationChecklistProvider = AsyncNotifierProvider.autoDispose
    .family<PreparationChecklistNotifier, PreparationChecklist, PreparationRef>(PreparationChecklistNotifier.new);

/// The activity blocks a preparation can be linked to, with their lines and what other
/// preparations already hold of them: see [upcomingActivitiesOf].
final upcomingActivitiesProvider = FutureProvider.autoDispose.family<List<UpcomingActivity>, PreparationRef>((
  ref,
  preparation,
) async {
  final user = ref.watch(currentUserIdProvider);
  final blocksApi = ref.read(scheduledBlocksApiProvider);
  final activitiesApi = ref.read(activitiesApiProvider);

  final blocks = await blocksApi.between(user, preparation.start, upcomingUntil(preparation.start));
  final upcoming = upcomingOf(preparation.start, blocks);
  final activityIds = {for (final block in upcoming) block.activityId!};
  final (activities, items) = await (
    Future.wait([for (final id in activityIds) activitiesApi.byId(id)]),
    ref.read(preparationItemsApiProvider).forBlocks(user, [for (final block in upcoming) block.id]),
  ).wait;
  final preparations = await blocksApi.byIds(user, {
    for (final item in items)
      if (item.preparationId != preparation.id) item.preparationId,
  });

  return upcomingActivitiesOf(
    preparationId: preparation.id,
    from: preparation.start,
    blocks: upcoming,
    activities: <String, ActivityData>{for (final activity in activities.nonNulls) activity.id: activity},
    items: items,
    preparations: {for (final block in preparations) block.id: block.label},
  );
});

/// The lines ticked in a preparation's upcoming activities: those it holds, until the user changes
/// them. Kept until the sheet closes; read again once saved.
class UpcomingSelectionNotifier extends Notifier<Set<LineKey>> {
  UpcomingSelectionNotifier(this.preparation);

  final PreparationRef preparation;

  @override
  Set<LineKey> build() => switch (ref.watch(upcomingActivitiesProvider(preparation))) {
    AsyncData(:final value) => linkedLines(value),
    _ => const {},
  };

  void toggleLine(PreparationItem line) => state = toggledLines(state, [line]);

  /// Every line of [activity] at once: see [toggledLines].
  void toggleActivity(UpcomingActivity activity) => state = toggledLines(state, activity.lines);
}

final upcomingSelectionProvider = NotifierProvider.autoDispose
    .family<UpcomingSelectionNotifier, Set<LineKey>, PreparationRef>(UpcomingSelectionNotifier.new);

/// Writes what a preparation holds.
class PreparationEditor {
  const PreparationEditor(this._ref);

  final Ref _ref;

  /// Links the lines [selected] among [upcoming] to [preparation], and unlinks the others it held:
  /// see [linkWrites]. Its checklist and upcoming activities are read again, even if a write
  /// failed part way, so they show what was saved.
  Future<void> link(PreparationRef preparation, List<UpcomingActivity> upcoming, Set<LineKey> selected) async {
    final api = _ref.read(preparationItemsApiProvider);
    final writes = linkWrites(upcoming, selected);
    try {
      for (final item in writes.create) {
        await api.create(item);
      }
      for (final id in writes.remove) {
        await api.remove(id);
      }
    } finally {
      _ref
        ..invalidate(preparationChecklistProvider(preparation))
        ..invalidate(upcomingActivitiesProvider(preparation));
    }
  }
}

final preparationEditorProvider = Provider(PreparationEditor.new);
