import 'package:ajil/features/activities/models/step.dart';
import 'package:ajil/features/activities/ui/_parts/supplies.dart';
import 'package:ajil/ui/content/html_text.dart';
import 'package:ajil/ui/content/surfaces.dart';
import 'package:ajil/ui/i18n/strings.g.dart';
import 'package:ajil/ui/theme/text.dart';
import 'package:ajil/ui/theme/tokens.dart';
import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

/// Everything a step says, below its title: its picture, its instructions and tips, and what it
/// takes. Shared by guided mode and the sheet's step overlay.
///
/// Its actions are ticked with [onTick], by their position, when it is given; [ticked] holds the
/// ones already ticked. Without it they are a numbered list to read.
class StepContent extends StatelessWidget {
  const StepContent({super.key, required this.step, this.ticked = const {}, this.onTick});

  final ActivityStep step;
  final Set<int> ticked;
  final ValueChanged<int>? onTick;

  @override
  Widget build(BuildContext context) {
    final t = context.t.activities;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpaces.spacing,
      children: [
        if (step.visualUrl.isNotEmpty)
          ClipRRect(
            borderRadius: context.theme.style.borderRadius.lg,
            child: Image.network(step.visualUrl, fit: BoxFit.contain),
          ),
        if (!hasAdvice(step))
          _Instructions(step, ticked: ticked, onTick: onTick)
        else
          FTabs(
            children: [
              .entry(
                label: Text(t.run.instructions),
                child: _Instructions(step, ticked: ticked, onTick: onTick),
              ),
              .entry(label: Text(t.run.tips), child: _Tips(step)),
            ],
          ),
        if (step.materials.isNotEmpty || step.resources.isNotEmpty)
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpaces.md,
              children: [
                Text(t.run.supplies, style: context.labelText),
                Supplies(materials: step.materials, resources: step.resources),
              ],
            ),
          ),
      ],
    );
  }
}

class _Instructions extends StatelessWidget {
  const _Instructions(this.step, {required this.ticked, required this.onTick});

  final ActivityStep step;
  final Set<int> ticked;
  final ValueChanged<int>? onTick;

  @override
  Widget build(BuildContext context) {
    final onTick = this.onTick;

    FTileMixin action(int index) {
      // A tile cuts its title to one line, and an action is often a sentence.
      final title = Text(step.actions[index], overflow: TextOverflow.visible);
      if (onTick == null) {
        return .tile(
          prefix: Text('${index + 1}.', style: context.labelText),
          title: title,
        );
      }

      void toggle() => onTick(index);
      return .tile(
        prefix: FCheckbox(value: ticked.contains(index), onChange: (_) => toggle()),
        title: title,
        onPress: toggle,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpaces.spacing,
      children: [
        if (!isBlankHtml(step.description))
          HtmlText(step.description, style: context.bodyText.copyWith(fontSize: context.headingText.fontSize)),
        if (step.actions.isNotEmpty)
          FTileGroup(
            label: Text(context.t.activities.run.actions),
            children: [for (var index = 0; index < step.actions.length; index++) action(index)],
          ),
      ],
    );
  }
}

class _Tips extends StatelessWidget {
  const _Tips(this.step);

  final ActivityStep step;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpaces.spacing,
      children: [
        if (!isBlankHtml(step.advice))
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpaces.xs,
              children: [
                Text(context.t.activities.run.advice, style: context.labelText),
                HtmlText(step.advice, style: context.captionText),
              ],
            ),
          ),
        for (final tip in step.tips)
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpaces.xs,
              children: [
                Text(tip.name, style: context.labelText),
                HtmlText(tip.description, style: context.captionText),
              ],
            ),
          ),
      ],
    );
  }
}
