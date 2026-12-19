import 'package:ajil/ui/i18n/strings.g.dart';
import 'package:ajil/ui/shell/layout.dart';
import 'package:ajil/ui/theme/text.dart';
import 'package:ajil/ui/theme/tokens.dart';
import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

/// Opens a bottom sheet over the current page and resolves to what it was closed with: the
/// sheet owns a promise, as `<Modal>` does on the web. Closing it any other way — ×, the
/// barrier, a swipe down, back — resolves to null.
///
/// On a wide screen it is a dialog in the middle of the screen instead, as `ResponsiveModal` is
/// on the web: a panel from the bottom of a large screen is far from everything.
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
  _Content content(BuildContext overlayContext) => _Content(
    title: title,
    body: builder(overlayContext),
    actions: actionsBuilder?.call(overlayContext),
    fullHeight: fullHeight,
  );

  if (context.isWide) {
    return showFDialog<T>(
      context: context,
      useRootNavigator: true,
      barrierLabel: context.t.ui.actions.close,
      builder: (dialogContext, style, animation) => FDialog(
        animation: animation,
        builder: (dialogContext, style) => FractionallySizedBox(
          heightFactor: fullHeight ? _maxHeight : null,
          child: Padding(
            padding: const EdgeInsets.only(top: AppSpaces.sm),
            child: content(dialogContext),
          ),
        ),
      ),
    );
  }

  return showFSheet<T>(
    context: context,
    side: .btt,
    useRootNavigator: true,
    mainAxisMaxRatio: _maxHeight,
    barrierLabel: context.t.ui.actions.close,
    builder: (sheetContext) => _BottomSheet(child: content(sheetContext)),
  );
}

/// The share of the screen's height a sheet or a dialog takes at most.
const _maxHeight = 0.85;

/// A panel from the bottom: its grip, then the content.
class _BottomSheet extends StatelessWidget {
  const _BottomSheet({required this.child});

  final _Content child;

  @override
  Widget build(BuildContext context) {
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
          mainAxisSize: child.fullHeight ? MainAxisSize.max : MainAxisSize.min,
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
            Flexible(fit: child.fullHeight ? FlexFit.tight : FlexFit.loose, child: child),
          ],
        ),
      ),
    );
  }
}

/// What a sheet and a dialog both show: × and the title, the body that scrolls, the actions.
class _Content extends StatelessWidget {
  const _Content({required this.title, required this.body, this.actions, this.fullHeight = false});

  final String title;
  final Widget body;
  final Widget? actions;
  final bool fullHeight;

  @override
  Widget build(BuildContext context) {
    const gutter = AppSpaces.page;

    return Column(
      mainAxisSize: fullHeight ? MainAxisSize.max : MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
    );
  }
}
