import 'package:ajil/features/activities/routes.dart';
import 'package:ajil/features/planning/models/block_runs.dart';
import 'package:ajil/features/planning/models/scheduled_block.dart';
import 'package:ajil/features/planning/routes.dart';
import 'package:ajil/features/planning/state/block_editor.dart';
import 'package:ajil/features/planning/state/block_run.dart';
import 'package:ajil/features/planning/state/preparation.dart';
import 'package:ajil/features/planning/ui/block/preparation_checklist.dart';
import 'package:ajil/features/planning/ui/block/upcoming_sheet.dart';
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

/// Adds a block at [start] on [day]: asks what to add — *Une activité*, *Un temps*, *Une
/// préparation* —, then opens the new block's page.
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
        FTile(
          prefix: const Icon(FLucideIcons.listChecks),
          title: Text(t.addPreparation),
          subtitle: Text(t.addPreparationHint),
          suffix: const Icon(FLucideIcons.chevronRight),
          onPress: () => Navigator.of(sheetContext).pop(BlockKind.preparation),
        ),
      ],
    ),
  );
}

/// A block's page, new or saved, full screen: a cross to leave it unsaved and *Enregistrer* in
/// its header. Its activity — *Choisir une activité* until one is picked, in the catalogue, which
/// comes back here — or its name, for a named time or a preparation; its day, its start and its
/// length; a preparation's checklist, and *Lier des activités*; a saved activity's guided mode, to
/// start, resume or run again; then the bin. Shows the block [openBlockProvider] holds.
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
    final draft? => _BlockForm(draft: draft),
    null => const AppPage(
      header: BackHeader(title: '', closes: true),
      body: ErrorView(),
    ),
  };
}

/// The page's header, fields and buttons. It owns the name's controller, so the field outlives
/// it no longer than the page does.
class _BlockForm extends ConsumerStatefulWidget {
  const _BlockForm({required this.draft});

  final BlockDraft draft;

  @override
  ConsumerState<_BlockForm> createState() => _BlockFormState();
}

class _BlockFormState extends ConsumerState<_BlockForm> {
  late var _draft = widget.draft;
  late final _label = TextEditingController(text: widget.draft.label);

  @override
  void dispose() {
    _label.dispose();
    super.dispose();
  }

  BlockDraft get _edited => _draft.isActivity ? _draft : _draft.copyWith(label: _label.text);

  /// The preparation as saved, which its checklist and upcoming activities are read for; null
  /// for another block, and until a new one is saved.
  late PreparationRef? _preparation = widget.draft.isPreparation && !widget.draft.isNew
      ? (id: widget.draft.id, start: startOf(widget.draft))
      : null;

  /// Saves the preparation as it stands — its upcoming activities start from its time, and its
  /// items point at it —, then opens them to link.
  Future<void> _link() async {
    final saved = await runAction(
      context,
      () => ref.read(blockEditorProvider).save(_edited),
      failure: context.t.planning.block.saveFailed,
    );
    if (saved == null || !mounted) return;

    final preparation = preparationRefOf(saved);
    setState(() {
      _draft = draftOf(saved);
      _preparation = preparation;
    });
    await showUpcomingSheet(context, preparation);
  }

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

    // An activity's name is on the page already: its title says what kind of block it is.
    final title = switch (_draft) {
      final draft when picksActivity => draft.isNew ? block.newActivityTitle : block.activityTitle,
      BlockDraft(isNew: false, :final label) => label,
      BlockDraft(isPreparation: true) => block.newPreparationTitle,
      _ => block.newTitle,
    };

    return AppPage(
      header: BackHeader(
        title: title,
        closes: true,
        trailing: [
          ValueListenableBuilder(
            valueListenable: _label,
            builder: (context, value, _) => FButton.icon(
              variant: .primary,
              semanticsLabel: t.ui.actions.save,
              onPress: canSave(_draft.isActivity ? _draft : _draft.copyWith(label: value.text)) ? _save : null,
              child: const Icon(FLucideIcons.save),
            ),
          ),
        ],
      ),
      body: PageScroll(
        children: [
          if (picksActivity)
            _ActivityField(
              name: activityId == null ? null : _draft.label,
              onPick: _pickActivity,
              onOpen: activityId == null ? null : () => context.push(ActivitiesRoutes.activity(activityId)),
            )
          else
            FTextField(
              control: .managed(controller: _label),
              label: Text(block.label),
              hint: _draft.isPreparation ? block.preparationLabelHint : block.labelHint,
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
          if (_draft.isPreparation) ...[
            PreparationChecklistView(preparation: _preparation),
            ValueListenableBuilder(
              valueListenable: _label,
              builder: (context, value, _) => FButton(
                variant: .outline,
                prefix: const Icon(FLucideIcons.link),
                onPress: canSave(_draft.copyWith(label: value.text)) ? _link : null,
                child: Text(t.planning.preparation.link),
              ),
            ),
          ],
          if (activityId != null && !_draft.isNew) _RunButton(blockId: _draft.id, activityId: activityId),
          // A named time has no bin yet: only an activity and a preparation get one here.
          if (!_draft.isNew && (picksActivity || _draft.isPreparation))
            FButton(
              variant: .destructive,
              prefix: const Icon(FLucideIcons.trash2),
              onPress: _remove,
              child: Text(block.remove),
            ),
        ],
      ),
    );
  }
}

/// An activity block's activity: *Choisir une activité* until one is picked; then its name, a
/// button to pick another, and one to see it.
class _ActivityField extends StatelessWidget {
  const _ActivityField({required this.name, required this.onPick, this.onOpen});

  /// Null until an activity is picked.
  final String? name;
  final VoidCallback onPick;
  final VoidCallback? onOpen;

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
        if (onOpen case final onOpen?)
          FButton(variant: .outline, prefix: const Icon(FLucideIcons.eye), onPress: onOpen, child: Text(block.open)),
      ],
    );
  }
}

/// Opens the block's activity in the guided mode, the run it starts linked to the block: *Lancer*
/// at first, *Reprendre à l'étape 3* while a run is started, and *Relancer* under *Activité
/// terminée* once one is finished.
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
        FButton(variant: .outline, prefix: Icon(icon), onPress: () => _open(context, ref, runs), child: Text(label)),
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
