import 'package:ajil/ui/i18n/strings.g.dart';
import 'package:ajil/ui/theme/text.dart';
import 'package:ajil/ui/theme/tokens.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';

/// Renders an [AsyncValue]: a spinner while it loads, the data once it is there. A read the
/// backend cannot answer yet (`UnimplementedError`, see ADR 0023) shows *Bientôt disponible*
/// rather than an error.
class AsyncView<T> extends StatelessWidget {
  const AsyncView({super.key, required this.value, required this.data, this.onRetry});

  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return switch (value) {
      AsyncData(:final value) => data(value),
      AsyncError(:final error) when error is UnimplementedError => const ComingSoonView(),
      AsyncError() => ErrorView(onRetry: onRetry),
      _ => const LoadingView(),
    };
  }
}

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppSpaces.xxl),
      child: const FCircularProgress(),
    ),
  );
}

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, this.onRetry});

  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpaces.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpaces.md,
          children: [
            const Icon(FLucideIcons.cloudAlert, size: 40),
            Text(context.t.ui.errors.generic, style: context.bodyText),
            if (onRetry != null)
              FButton(
                variant: .outline,
                mainAxisSize: MainAxisSize.min,
                onPress: onRetry,
                child: Text(context.t.ui.actions.retry),
              ),
          ],
        ),
      ),
    );
  }
}

/// What stands in for a screen, or a part of one, that is not built yet. [wireframe] is its id
/// in the Figma file, so whoever builds it knows where to look.
class ComingSoonView extends StatelessWidget {
  const ComingSoonView({super.key, this.wireframe});

  final String? wireframe;

  @override
  Widget build(BuildContext context) {
    final t = context.t.ui.comingSoon;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpaces.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpaces.sm,
          children: [
            const Icon(FLucideIcons.hammer, size: 40),
            Text(t.title, style: context.headingText),
            Text(t.body, style: context.captionText, textAlign: TextAlign.center),
            if (wireframe != null) Text(t.wireframe(id: wireframe!).toUpperCase(), style: context.overlineText),
          ],
        ),
      ),
    );
  }
}
