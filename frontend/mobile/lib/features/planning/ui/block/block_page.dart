import 'package:ajil/features/activities/routes.dart';
import 'package:ajil/features/planning/models/block_runs.dart';
import 'package:ajil/features/planning/models/scheduled_block.dart';
import 'package:ajil/features/planning/routes.dart';
import 'package:ajil/features/planning/state/block_editor.dart';
import 'package:ajil/features/planning/state/block_run.dart';
import 'package:ajil/features/planning/ui/block/preparation_checklist.dart';
import 'package:ajil/features/planning/ui/calendar_dates.dart';
import 'package:ajil/features/planning/ui/planning_text.dart';
import 'package:ajil/ui/async/async_view.dart';
import 'package:ajil/ui/async/run_action.dart';
import 'package:ajil/ui/i18n/strings.g.dart';
import 'package:ajil/ui/overlays/sheet.dart';
import 'package:ajil/ui/shell/page.dart';
import 'package:ajil/ui/theme/text.dart';
import 'package:ajil/ui/theme/tokens.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';

/// Adds a block at [start] on [day]: asks what to add — *Une activité*, *Un temps* —, then opens
/// the new block's page.
Future<void> startAdding(BuildContext context, WidgetRef ref, {required DateTime day, required int start}) async {
  final kind = await _askBlockKind(context);
  if (kind == null || !context.mounted) return;
  openBlock(context, ref, BlockDraft(day: day, start: start, kind: kind));
}

/// Opens [draft]'s page, over the planning.
void openBlock(BuildContext context, WidgetRef ref, BlockDraft draft) {
  ref.read(openBlockProvider.notifier).open(draft);
  context.push(PlanningRoutes.block);
}

Future<BlockKind?> _askBlockKind(BuildContext context) {
  final t = context.t.planning.block;

  return showAppSheet<BlockKind>(
    context,
    title: t.addTitle,
    builder: (sheetContext) => FTileGroup(
      children: [
        FTile(
          prefix: const Icon(FLucideIcons.bookOpen),
          title: Text(t.addActivity),
          subtitle: Text(t.addActivityHint),
          suffix: const Icon(FLucideIcons.chevronRight),
          onPress: () => Navigator.of(sheetContext).pop(BlockKind.activity),
        ),
        FTile(
          prefix: const Icon(FLucideIcons.clock),
          title: Text(t.addNamed),
          subtitle: Text(t.addNamedHint),
          suffix: const Icon(FLucideIcons.chevronRight),
          onPress: () => Navigator.of(sheetContext).pop(BlockKind.time),
        ),
      ],
    ),
  );
}

/// A block's page, new or saved, full screen, with a cross to leave it unsaved. A saved block
/// opens to read: its activity or its name, its day, its start and its length, as text; an
/// activity's checklist; in its header, a pen to edit it and a menu — *Voir l'activité*,
/// *Retirer* —; and, at the bottom, *Lancer* its guided mode. Edited — a new block always is —,
/// its fields change instead, with *Enregistrer* in the header: its activity — *Choisir une
/// activité* until one is picked, in the catalogue, which comes back here — or its name, for a
/// named time; its day, its start and its length. Shows the block [openBlockProvider] holds.
class BlockPage extends ConsumerStatefulWidget {
  const BlockPage({super.key});

  @override
  ConsumerState<BlockPage> createState() => _BlockPageState();
}

class _BlockPageState extends ConsumerState<BlockPage> {
  /// Read once, as the page opens. Null when it is reached with no block open: a link from
  /// outside, or after a restart.
  late final _opened = ref.read(openBlockProvider);

  @override
  Widget build(BuildContext context) => switch (_opened) {
    final opened? => _BlockForm(draft: opened.draft, editing: opened.editing),
    null => const AppPage(
      header: BackHeader(title: '', closes: true),
      body: ErrorView(),
    ),
  };
}

/// The page's header, fields and buttons. It owns the name's controller, so the field outlives
/// it no longer than the page does.
class _BlockForm extends ConsumerStatefulWidget {
  const _BlockForm({required this.draft, required this.editing});

  final BlockDraft draft;
  final bool editing;

  @override
  ConsumerState<_BlockForm> createState() => _BlockFormState();
}

class _BlockFormState extends ConsumerState<_BlockForm> {
  late var _draft = widget.draft;
  late var _editing = widget.editing;
  late final _label = TextEditingController(text: widget.draft.label);

  @override
  void dispose() {
    _label.dispose();
    super.dispose();
  }

  BlockDraft get _edited => _draft.isActivity ? _draft : _draft.copyWith(label: _label.text);

  /// Saves the block, then back to the planning, which shows its day.
  Future<void> _save() async {
    final draft = _edited;
    final saved = await runAction(context, () async {
      await ref.read(blockEditorProvider).save(draft);
      return true;
    }, failure: context.t.planning.block.saveFailed);
    if (saved == true && mounted) Navigator.of(context).pop();
  }

  Future<void> _remove() async {
    final removed = await runAction(context, () async {
      await ref.read(blockEditorProvider).remove(_draft.id);
      return true;
    }, failure: context.t.planning.block.removeFailed);
    if (removed == true && mounted) Navigator.of(context).pop();
  }

  /// To the catalogue, to pick the block's activity; picked, it comes back to this page with it,
  /// as the page was left.
  void _pickActivity() {
    ref.read(pickingProvider.notifier).start(_edited);
    context.go(ActivitiesRoutes.catalogue);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final block = t.planning.block;
    final activityId = _draft.activityId;
    final picksActivity = _draft.kind == BlockKind.activity || activityId != null;
    // A saved activity, as it was opened: it runs, and its checklist shows. Another activity
    // picked has nothing ticked yet: its checklist shows once it is saved.
    final planned = activityId != null && !_draft.isNew && activityId == widget.draft.activityId
        ? (blockId: _draft.id, activityId: activityId)
        : null;

    // An activity's name is on the page already: its title says what kind of block it is.
    final title = switch (_draft) {
      final draft when picksActivity => draft.isNew ? block.newActivityTitle : block.activityTitle,
      BlockDraft(isNew: false, :final label) => label,
      _ => block.newTitle,
    };

    return AppPage(
      header: BackHeader(
        title: title,
        closes: true,
        trailing: _editing
            ? [
                ValueListenableBuilder(
                  valueListenable: _label,
                  builder: (context, value, _) => FButton.icon(
                    variant: .primary,
                    semanticsLabel: t.ui.actions.save,
                    onPress: canSave(_draft.isActivity ? _draft : _draft.copyWith(label: value.text)) ? _save : null,
                    child: const Icon(FLucideIcons.save),
                  ),
                ),
              ]
            : [
                FButton.icon(
                  variant: .ghost,
                  semanticsLabel: t.ui.actions.edit,
                  onPress: () => setState(() => _editing = true),
                  child: const Icon(FLucideIcons.pen),
                ),
                _MoreMenu(
                  onOpen: activityId == null ? null : () => context.push(ActivitiesRoutes.activity(activityId)),
                  onRemove: _remove,
                ),
              ],
      ),
      body: PageScroll(
        children: _editing
            ? [
                if (picksActivity)
                  _ActivityField(name: activityId == null ? null : _draft.label, onPick: _pickActivity)
                else
                  FTextField(
                    control: .managed(controller: _label),
                    label: Text(block.label),
                    hint: block.labelHint,
                    maxLength: 200,
                  ),
                FDateField.calendar(
                  label: Text(block.date),
                  format: (context, date, _) => fullDayText(context.t, fromCalendarDate(date)),
                  selectionControl: .managedSingle(
                    initial: toCalendarDate(_draft.day),
                    toggleable: false,
                    onChange: (date) {
                      if (date != null) _draft = _draft.copyWith(day: fromCalendarDate(date));
                    },
                  ),
                ),
                Row(
                  spacing: AppSpaces.spacing,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _MinutesField(
                        label: block.start,
                        icon: FLucideIcons.clock4,
                        minutes: _draft.start,
                        onChange: (minutes) => _draft = _draft.copyWith(start: minutes),
                      ),
                    ),
                    Expanded(
                      child: _MinutesField(
                        label: block.length,
                        icon: FLucideIcons.hourglass,
                        minutes: _draft.minutes,
                        onChange: (minutes) => _draft = _draft.copyWith(minutes: blockLengthOf(minutes)),
                      ),
                    ),
                  ],
                ),
              ]
            : [
                if (activityId != null) Text(_draft.label, style: context.headingText),
                // On one line while it fits; a narrow screen wraps it.
                Row(
                  spacing: AppSpaces.spacing,
                  
                  children: [
                    _Fact(label: block.date, icon: FLucideIcons.calendar, text: fullDayText(t, _draft.day)),
                    Spacer(),
                    _Fact(label: block.start, icon: FLucideIcons.clock4, text: clockText(t, _draft.start)),
                  ],
                ),
                if (planned != null) PreparationChecklistView(planned: planned),
              ],
      ),
      actions: _editing || planned == null
          ? null
          : BottomActionBar(
              children: [_RunButton(blockId: planned.blockId, activityId: planned.activityId)],
            ),
    );
  }
}

/// A saved block's actions, behind a button in the header: *Voir l'activité*, for an activity,
/// and *Retirer*.
class _MoreMenu extends StatelessWidget {
  const _MoreMenu({required this.onRemove, this.onOpen});

  /// Null for a named time: it has no activity to see.
  final VoidCallback? onOpen;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final block = context.t.planning.block;

    FItem item(
      FPopoverController controller,
      IconData icon,
      String title,
      VoidCallback onPress, {
      FItemVariant variant = .primary,
    }) => FItem(
      variant: variant,
      prefix: Icon(icon),
      title: Text(title),
      onPress: () {
        controller.hide();
        onPress();
      },
    );

    return FPopoverMenu(
      menuAnchor: .topRight,
      childAnchor: .bottomRight,
      menuBuilder: (context, controller, _) => [
        FItemGroup(
          children: [
            if (onOpen case final onOpen?) item(controller, FLucideIcons.eye, block.open, onOpen),
            item(controller, FLucideIcons.trash2, block.remove, onRemove, variant: .destructive),
          ],
        ),
      ],
      builder: (context, controller, _) => FButton.icon(
        variant: .ghost,
        semanticsLabel: context.t.ui.actions.more,
        onPress: controller.toggle,
        child: const Icon(FLucideIcons.ellipsisVertical),
      ),
    );
  }
}

/// One of a saved block's facts, as text behind [icon]: its day, its start, its length. [label]
/// is read out, not shown.
class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.icon, required this.text});

  final String label;
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      label: label,
      child: Row(mainAxisSize: MainAxisSize.min, spacing: AppSpaces.sm, children: [Icon(icon), Text(text)]),
    ),
  );
}

/// An activity block's activity, being edited: *Choisir une activité* until one is picked; then
/// its name, and a button to pick another.
class _ActivityField extends StatelessWidget {
  const _ActivityField({required this.name, required this.onPick});

  /// Null until an activity is picked.
  final String? name;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final block = context.t.planning.block;
    final name = this.name;

    if (name == null) {
      return FButton(
        variant: .outline,
        prefix: const Icon(FLucideIcons.bookOpen),
        onPress: onPick,
        child: Text(block.chooseActivity),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpaces.sm,
      children: [
        Text(name, style: context.headingText),
        FButton(variant: .outline, prefix: const Icon(FLucideIcons.pen), onPress: onPick, child: Text(block.change)),
      ],
    );
  }
}

/// Opens the block's activity in the guided mode, the run it starts linked to the block: *Lancer*
/// at first, *Reprendre à l'étape 3* while a run is started, and *Relancer* under *Activité
/// terminée* once one is finished. Sits in the page's bottom bar.
class _RunButton extends ConsumerWidget {
  const _RunButton({required this.blockId, required this.activityId});

  final String blockId;
  final String activityId;

  Future<void> _open(BuildContext context, WidgetRef ref, BlockRuns runs) async {
    final router = GoRouter.of(context);
    // Like the activity's own play button, the run opens even when its start could not be saved.
    final step =
        await runAction(
          context,
          () => ref.read(blockRunnerProvider).open(blockId: blockId, activityId: activityId, runs: runs),
          failure: context.t.activities.run.historyRefused,
        ) ??
        1;
    router.push(ActivitiesRoutes.run(activityId, step));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.planning.block;

    // Until its runs are read the button waits, so that it does not start a run beside one to
    // resume; when they cannot be read, it starts one.
    final runs = switch (ref.watch(blockRunsProvider(blockId))) {
      AsyncData(:final value) => value,
      AsyncError() => const BlockRuns(),
      _ => null,
    };
    if (runs == null) return const SizedBox.shrink();

    final (icon, label) = switch (runs.progress) {
      BlockProgress.planned => (FLucideIcons.play, t.run),
      BlockProgress.started => (FLucideIcons.circlePlay, t.resume(step: runs.stepToOpen)),
      BlockProgress.finished => (FLucideIcons.rotateCcw, t.runAgain),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpaces.sm,
      children: [
        if (runs.progress == BlockProgress.finished)
          Row(
            spacing: AppSpaces.sm,
            children: [
              const Icon(FLucideIcons.circleCheck),
              Text(t.finished, style: context.labelText),
            ],
          ),
        FButton(prefix: Icon(icon), onPress: () => _open(context, ref, runs), child: Text(label)),
      ],
    );
  }
}

/// A time of day, or a length, in minutes: *9h30* behind [icon], in a field that opens wheels of
/// hours and five minutes. [label] is read out, not shown.
class _MinutesField extends StatelessWidget {
  const _MinutesField({required this.label, required this.icon, required this.minutes, required this.onChange});

  final String label;
  final IconData icon;
  final int minutes;
  final ValueChanged<int> onChange;

  @override
  Widget build(BuildContext context) {
    // A day long does not fit a clock: it shows as the last time one has.
    final shown = minutes.clamp(0, minutesPerDay - blockStepMinutes);
    return Semantics(
      label: label,
      child: FTimeField.picker(
        hour24: true,
        prefixBuilder: (context, style, variants) => FTextField.prefixIconBuilder(context, style, variants, Icon(icon)),
        minuteInterval: blockStepMinutes,
        format: (context, time, _) => clockText(context.t, time.hour * 60 + time.minute),
        control: .managed(
          initial: FTime(shown ~/ 60, shown % 60),
          onChange: (time) {
            if (time != null) onChange(time.hour * 60 + time.minute);
          },
        ),
      ),
    );
  }
}
