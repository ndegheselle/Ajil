import 'package:ajil/ui/i18n/strings.g.dart';
import 'package:ajil/ui/theme/text.dart';
import 'package:ajil/ui/theme/tokens.dart';
import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

/// Opens a bottom sheet over the current page and resolves to what it was closed with: the
/// sheet owns a promise, as `<Modal>` does on the web. Closing it any other way — ×, the
/// barrier, a swipe down, back — resolves to null.
///
/// A sheet sizes to its body unless [fullHeight], which keeps it at its full height whatever
/// the body: for a body that changes in place, so the sheet does not jump as it does.
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
  WidgetBuilder? actionsBuilder,
  bool fullHeight = false,
}) {
  return showFSheet<T>(
    context: context,
    side: .btt,
    useRootNavigator: true,
    mainAxisMaxRatio: 0.85,
    barrierLabel: context.t.ui.actions.close,
    builder: (sheetContext) =>
        _Sheet(
          title: title,
          body: builder(sheetContext),
          actions: actionsBuilder?.call(sheetContext),
          fullHeight: fullHeight,
        ),
  );
}

class _Sheet extends StatelessWidget {
  const _Sheet({required this.title, required this.body, this.actions, this.fullHeight = false});

  final String title;
  final Widget body;
  final Widget? actions;
  final bool fullHeight;

  @override
  Widget build(BuildContext context) {
    const gutter = AppSpaces.page;
    final colors = context.theme.colors;
    final style = context.theme.style;
    final radius = style.borderRadius.md;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.background,
        border: Border(top: BorderSide(color: colors.border, width: style.borderWidth)),
        borderRadius: BorderRadius.only(topLeft: radius.topLeft, topRight: radius.topRight),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: fullHeight ? MainAxisSize.max : MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: AppSpaces.sm),
              child: Center(
                child: Container(
                  width: 40,
                  height: 6,
                  decoration: BoxDecoration(color: colors.border, borderRadius: radius),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(gutter - AppSpaces.sm, AppSpaces.xs, gutter - AppSpaces.sm, AppSpaces.xs),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: FButton.icon(
                      variant: .ghost,
                      semanticsLabel: context.t.ui.actions.close,
                      onPress: () => Navigator.of(context).pop(),
                      child: const Icon(FLucideIcons.x, size: 18),
                    ),
                  ),
                  // The side padding keeps a long title clear of the close button.
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpaces.xxxl),
                    child: Text(
                      title,
                      style: context.titleText,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            Flexible(
              fit: fullHeight ? FlexFit.tight : FlexFit.loose,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(gutter, AppSpaces.xs, gutter, gutter),
                child: body,
              ),
            ),
            if (actions != null) Padding(padding: const EdgeInsets.fromLTRB(gutter, 0, gutter, AppSpaces.md), child: actions),
          ],
        ),
      ),
    );
  }
}
