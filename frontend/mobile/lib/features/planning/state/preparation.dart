import 'package:ajil/features/activities/api/activities_api.dart';
import 'package:ajil/features/planning/api/preparation_items_api.dart';
import 'package:ajil/features/planning/models/preparation.dart';
import 'package:ajil/features/planning/state/planning.dart';
import 'package:ajil/features/user/state/session.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A saved activity block, as its checklist is read for: its id, and its activity's.
typedef PlannedActivityRef = ({String blockId, String activityId});

/// An activity block's checklist: see [checklistOf]. Ticking a line shows at once, and goes back if
/// saving fails; saved, the planning reads where the block stands again.
class PreparationChecklistNotifier extends AsyncNotifier<PreparationChecklist> {
  PreparationChecklistNotifier(this.planned);

  final PlannedActivityRef planned;

  @override
  Future<PreparationChecklist> build() async {
    final user = ref.watch(currentUserIdProvider);
    final (activity, items) = await (
      ref.read(activitiesApiProvider).byId(planned.activityId),
      ref.read(preparationItemsApiProvider).forBlocks(user, [planned.blockId]),
    ).wait;
    if (activity == null) return const PreparationChecklist();
    return checklistOf(activity, blockId: planned.blockId, user: user, items: items);
  }

  Future<void> toggle(PreparationItem line) async {
    final checklist = state.value;
    if (checklist == null) return;

    final api = ref.read(preparationItemsApiProvider);
    final id = checklist.ticked[keyOf(line)];
    // Still being ticked: it has no item to untick yet.
    if (id == '') return;
    // Shown ticked at once; the item's id follows once it is saved.
    state = AsyncData(checklist.withTicked(line, id == null ? '' : null));
    try {
      if (id == null) {
        final item = await api.tick(line);
        if (state.value case final current?) state = AsyncData(current.withTicked(line, item.id));
      } else {
        await api.untick(id);
      }
    } catch (_) {
      if (state.value case final current?) state = AsyncData(current.withTicked(line, id));
      rethrow;
    } finally {
      ref.invalidate(periodItemsProvider);
    }
  }
}

final preparationChecklistProvider = AsyncNotifierProvider.autoDispose
    .family<PreparationChecklistNotifier, PreparationChecklist, PlannedActivityRef>(PreparationChecklistNotifier.new);
