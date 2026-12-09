import 'package:ajil/features/planning/api/scheduled_blocks_api.dart';
import 'package:ajil/features/planning/models/scheduled_block.dart';
import 'package:ajil/features/planning/state/planning.dart';
import 'package:ajil/features/user/state/session.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A block open on its page, and whether its fields are being changed there.
typedef OpenBlock = ({BlockDraft draft, bool editing});

/// The block open on its page, as the user left it there, or null when none is open. Kept in
/// memory only: the page reads it as it opens, and again on coming back from picking an activity.
class OpenBlockNotifier extends Notifier<OpenBlock?> {
  @override
  OpenBlock? build() => null;

  /// Opens [draft]'s page: to read it when it is saved, unless [editing]; a new block is always
  /// being edited.
  void open(BlockDraft draft, {bool editing = false}) => state = (draft: draft, editing: editing || draft.isNew);
}

final openBlockProvider = NotifierProvider<OpenBlockNotifier, OpenBlock?>(OpenBlockNotifier.new);

/// The block waiting for its activity while the user picks one in the catalogue — a new one at
/// the slot chosen, or one being changed —, or null outside picking. Kept in memory only.
class PickingNotifier extends Notifier<BlockDraft?> {
  @override
  BlockDraft? build() => null;

  /// Leaves [draft]'s page to pick its activity; the page opens again as it was left, editing.
  void start(BlockDraft draft) {
    ref.read(openBlockProvider.notifier).open(draft, editing: true);
    state = draft;
  }

  /// The activity picked: the block's page opens again with it — see [withActivity] —, not saved
  /// yet. Nothing when not picking.
  void pick({required String activityId, required String name, required int playMinutes}) {
    final draft = state;
    if (draft == null) return;
    ref
        .read(openBlockProvider.notifier)
        .open(withActivity(draft, activityId: activityId, name: name, playMinutes: playMinutes), editing: true);
    state = null;
  }

  /// Stops picking: the block's page opens again as it was left.
  void cancel() => state = null;
}

final pickingProvider = NotifierProvider<PickingNotifier, BlockDraft?>(PickingNotifier.new);

/// The block just added, until the hours showing its day scroll to it; another mode forgets it.
class JustAddedNotifier extends Notifier<ScheduledBlock?> {
  @override
  ScheduledBlock? build() {
    ref.watch(calendarProvider.select((view) => view.mode));
    return null;
  }

  void added(ScheduledBlock block) => state = block;

  void shown() => state = null;
}

final justAddedProvider = NotifierProvider<JustAddedNotifier, ScheduledBlock?>(JustAddedNotifier.new);

/// Writes the user's blocks, then reads the planning again.
class BlockEditor {
  const BlockEditor(this._ref);

  final Ref _ref;

  ScheduledBlocksApi get _api => _ref.read(scheduledBlocksApiProvider);

  /// Creates [draft], or writes it over the block it changes; then stops picking and shows its
  /// day — a new block, at its time. Resolves to the block as saved, with its id. When saving
  /// fails, nothing changes.
  Future<ScheduledBlock> save(BlockDraft draft) async {
    final block = blockOf(draft, _ref.read(currentUserIdProvider));
    final saved = draft.isNew ? await _api.create(block) : block;
    if (!draft.isNew) await _api.update(block);

    _ref.read(pickingProvider.notifier).cancel();
    _ref.read(calendarProvider.notifier).select(draft.day);
    if (draft.isNew) _ref.read(justAddedProvider.notifier).added(saved);
    _ref.invalidate(periodItemsProvider);
    return saved;
  }

  /// Moves [block] to [start] on [day], as long as it was: see [movedTo].
  Future<void> move(ScheduledBlock block, DateTime day, int start) async {
    await _api.update(movedTo(block, day, start));
    _ref.invalidate(periodItemsProvider);
  }

  Future<void> remove(String id) async {
    await _api.remove(id);
    _ref.invalidate(periodItemsProvider);
  }
}

final blockEditorProvider = Provider(BlockEditor.new);
