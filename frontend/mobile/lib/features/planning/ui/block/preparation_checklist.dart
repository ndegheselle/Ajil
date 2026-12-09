import 'package:ajil/features/planning/models/preparation.dart';
import 'package:ajil/features/planning/state/preparation.dart';
import 'package:ajil/ui/async/async_view.dart';
import 'package:ajil/ui/async/run_action.dart';
import 'package:ajil/ui/i18n/strings.g.dart';
import 'package:ajil/ui/theme/text.dart';
import 'package:ajil/ui/theme/tokens.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';

/// A planned activity's checklist, on its block's page: *À préparer* and how much of it is ticked,
/// then its material — its own, then each workshop's — and its set-up. Ticking a line saves it.
class PreparationChecklistView extends ConsumerWidget {
  const PreparationChecklistView({super.key, required this.planned});

  final PlannedActivityRef planned;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.planning.preparation;
    final provider = preparationChecklistProvider(planned);
    return AsyncView(
      value: ref.watch(provider),
      onRetry: () => ref.invalidate(provider),
      data: (checklist) => _Checklist(
        checklist: checklist,
        onToggle: (line) => runAction(context, () => ref.read(provider.notifier).toggle(line), failure: t.toggleFailed),
      ),
    );
  }
}

class _Checklist extends StatelessWidget {
  const _Checklist({required this.checklist, required this.onToggle});

  final PreparationChecklist checklist;
  final ValueChanged<PreparationItem> onToggle;

  @override
  Widget build(BuildContext context) {
    final t = context.t.planning.preparation;
    final progress = checklist.progress;
    final own = checklist.own;
    final workshops = checklist.workshops;
    final setup = checklist.setup;

    FTileMixin tile(PreparationItem line) => .tile(
      prefix: FCheckbox(value: checklist.isTicked(line), onChange: (_) => onToggle(line)),
      title: Text(line.label),
      subtitle: line.quantity.isEmpty ? null : Text(line.quantity),
      onPress: () => onToggle(line),
    );
    Widget heading(String text) => Text(text, style: context.bodyText.copyWith(fontWeight: FontWeight.w600));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpaces.md,
      children: [
        Row(
          spacing: AppSpaces.sm,
          children: [
            Expanded(child: Text(t.title, style: context.headingText)),
            if (progress.total > 0 && checklist.ready) ...[
              Icon(FLucideIcons.clipboardCheck, size: 16, color: context.theme.colors.primary),
              Text(t.ready, style: context.labelText),
            ] else if (progress.total > 0)
              Text(
                t.progress(done: progress.done, total: progress.total),
                style: context.captionText,
              ),
          ],
        ),
        if (progress.total == 0) Text(t.empty, style: context.captionText),
        if (own.isNotEmpty || workshops.isNotEmpty) heading(t.material),
        if (own.isNotEmpty) FTileGroup(children: [for (final line in own) tile(line)]),
        // A workshop's name reads under the material's heading, not above it as a group's label would.
        for (final workshop in workshops) ...[
          Text(t.workshop(name: workshop.workshop), style: context.captionText),
          FTileGroup(children: [for (final line in workshop.lines) tile(line)]),
        ],
        if (setup.isNotEmpty) ...[
          heading(t.setup),
          FTileGroup(children: [for (final line in setup) tile(line)]),
        ],
      ],
    );
  }
}
