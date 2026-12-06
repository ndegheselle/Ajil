import 'package:ajil/features/activities/routes.dart';
import 'package:ajil/features/planning/models/scheduled_block.dart';
import 'package:ajil/features/planning/state/block_editor.dart';
import 'package:ajil/features/planning/state/preparation.dart';
import 'package:ajil/features/planning/ui/block/preparation_checklist.dart';
import 'package:ajil/features/planning/ui/block/upcoming_sheet.dart';
import 'package:ajil/features/planning/ui/calendar_dates.dart';
import 'package:ajil/features/planning/ui/planning_text.dart';
import 'package:ajil/ui/async/run_action.dart';
import 'package:ajil/ui/i18n/strings.g.dart';
import 'package:ajil/ui/overlays/sheet.dart';
import 'package:ajil/ui/theme/text.dart';
import 'package:ajil/ui/theme/tokens.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';

/// Adds a block at [start] on [day]: asks what to add, then *Une activité* opens the catalogue
/// to pick it, the edit sheet opening once it is picked; *Un temps* and *Une préparation* open the
/// edit sheet at once.
Future<void> startAdding(BuildContext context, WidgetRef ref, {required DateTime day, required int start}) async {
  final kind = await _askBlockKind(context);
  if (kind == null || !context.mounted) return;

  final draft = BlockDraft(day: day, start: start, kind: kind);
  if (kind != BlockKind.activity) {
    await showBlockSheet(context, draft);
    return;
  }
  ref.read(pickingProvider.notifier).start(draft);
  context.go(ActivitiesRoutes.catalogue);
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

/// The edit sheet of a block, new or saved: its activity — or its name, for a named time or a
/// preparation —, its day, its start and its length; a preparation's checklist, and
/// *Lier des activités*; then its actions: remove, replace or see the activity, save. Resolves to
/// true once it was saved or removed.
Future<bool?> showBlockSheet(BuildContext context, BlockDraft draft) {
  final t = context.t.planning.block;

  return showAppSheet<bool>(
    context,
    title: switch (draft) {
      BlockDraft(isNew: false) => draft.label,
      BlockDraft(isPreparation: true) => t.newPreparationTitle,
      _ => t.newTitle,
    },
    builder: (sheetContext) => _BlockForm(draft: draft),
  );
}

/// The sheet's fields and buttons. It owns the name's controller, so the field outlives it no
/// longer than the sheet does.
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

  Future<void> _save() async {
    final draft = _edited;
    final saved = await runAction(context, () async {
      await ref.read(blockEditorProvider).save(draft);
      return true;
    }, failure: context.t.planning.block.saveFailed);
    if (saved == true && mounted) Navigator.of(context).pop(true);
  }

  Future<void> _remove() async {
    final removed = await runAction(context, () async {
      await ref.read(blockEditorProvider).remove(_draft.id);
      return true;
    }, failure: context.t.planning.block.removeFailed);
    if (removed == true && mounted) Navigator.of(context).pop(true);
  }

  /// Back to the catalogue, to pick another activity for this block, at the same place.
  void _changeActivity() {
    final router = GoRouter.of(context);
    ref.read(pickingProvider.notifier).start(_edited);
    Navigator.of(context).pop();
    router.go(ActivitiesRoutes.catalogue);
  }

  void _openActivity(String activityId) {
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    router.push(ActivitiesRoutes.activity(activityId));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final block = t.planning.block;
    final activityId = _draft.activityId;

    FButton saveButton({required bool enabled}) => FButton.icon(
      variant: .primary,
      semanticsLabel: t.ui.actions.save,
      onPress: enabled ? _save : null,
      child: const Icon(FLucideIcons.save),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpaces.md,
      children: [
        if (activityId == null)
          FTextField(
            control: .managed(controller: _label),
            label: Text(block.label),
            hint: _draft.isPreparation ? block.preparationLabelHint : block.labelHint,
            maxLength: 200,
          )
        else
          Text(_draft.label, style: context.headingText),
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
        Row(
          spacing: AppSpaces.spacing,
          children: [
            if (activityId != null) ...[
              saveButton(enabled: true),
              Spacer(),
              FButton.icon(
                variant: .outline,
                semanticsLabel: block.change,
                onPress: _changeActivity,
                child: const Icon(FLucideIcons.pen),
              ),
              FButton.icon(
                variant: .outline,
                semanticsLabel: block.open,
                onPress: () => _openActivity(activityId),
                child: const Icon(FLucideIcons.eye),
              ),
              Spacer(),
              if (!_draft.isNew)
                FButton.icon(
                  variant: .destructive,
                  semanticsLabel: block.remove,
                  onPress: _remove,
                  child: const Icon(FLucideIcons.trash2),
                ),
            ] else ...[
              ValueListenableBuilder(
                valueListenable: _label,
                builder: (context, value, _) => saveButton(enabled: canSave(_draft.copyWith(label: value.text))),
              ),
              // A named time has no bin yet: only a preparation gets one here.
              if (_draft.isPreparation && !_draft.isNew) ...[
                Spacer(),
                FButton.icon(
                  variant: .destructive,
                  semanticsLabel: block.remove,
                  onPress: _remove,
                  child: const Icon(FLucideIcons.trash2),
                ),
              ],
            ],
          ],
        ),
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
