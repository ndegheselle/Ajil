import 'package:ajil/core/data/mapper.dart';
import 'package:ajil/ui/i18n/strings.g.dart';
import 'package:ajil/ui/overlays/sheet.dart';
import 'package:ajil/ui/theme/tokens.dart';
import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

/// A swipe faster than this, in logical pixels per second, moves to the next or previous item.
const _swipeVelocity = 300.0;

/// Opens [items] in a sheet, one at a time, on the one at [index]: a swipe or *Précédent* /
/// *Suivant* moves through the others without closing it. [itemBuilder] draws one, given its
/// position. The sheet keeps its full height, so it does not jump as items of different lengths
/// come and go.
Future<void> showPagerSheet<T extends Identified>(
  BuildContext context, {
  required String title,
  required List<T> items,
  required int index,
  required Widget Function(BuildContext context, T item, int index) itemBuilder,
}) async {
  // Shared by the body and the buttons, which the sheet builds apart.
  final current = ValueNotifier(index);
  try {
    await showAppSheet<void>(
      context,
      title: title,
      builder: (_) => _Pager(items: items, current: current, itemBuilder: itemBuilder),
      actionsBuilder: (_) => _PagerButtons(count: items.length, current: current),
      fullHeight: true,
    );
  } finally {
    current.dispose();
  }
}

class _Pager<T extends Identified> extends StatefulWidget {
  const _Pager({required this.items, required this.current, required this.itemBuilder});

  final List<T> items;
  final ValueNotifier<int> current;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;

  @override
  State<_Pager<T>> createState() => _PagerState<T>();
}

class _PagerState<T extends Identified> extends State<_Pager<T>> {
  late var _shown = widget.current.value;

  /// 1 when the item shown came from the right (moving forward), -1 from the left.
  var _from = 1;

  @override
  void initState() {
    super.initState();
    widget.current.addListener(_moved);
  }

  @override
  void dispose() {
    widget.current.removeListener(_moved);
    super.dispose();
  }

  void _moved() {
    setState(() {
      _from = widget.current.value >= _shown ? 1 : -1;
      _shown = widget.current.value;
    });
    // Each item opens at its top.
    final position = Scrollable.maybeOf(context)?.position;
    if (position != null && position.hasPixels) position.jumpTo(position.minScrollExtent);
  }

  void _swiped(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    final target = _shown + (velocity < -_swipeVelocity ? 1 : (velocity > _swipeVelocity ? -1 : 0));
    if (target >= 0 && target < widget.items.length) widget.current.value = target;
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.items[_shown];

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragEnd: _swiped,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        layoutBuilder: (current, previous) => Stack(alignment: Alignment.topCenter, children: [...previous, ?current]),
        transitionBuilder: (child, animation) {
          // The incoming item slides in from the side it came from; the outgoing one fades.
          final incoming = child.key == ValueKey(item.id);
          final offset = Tween(begin: Offset(incoming ? 0.15 * _from : 0, 0), end: Offset.zero).animate(animation);
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(position: offset, child: child),
          );
        },
        child: KeyedSubtree(key: ValueKey(item.id), child: widget.itemBuilder(context, item, _shown)),
      ),
    );
  }
}

class _PagerButtons extends StatelessWidget {
  const _PagerButtons({required this.count, required this.current});

  final int count;
  final ValueNotifier<int> current;

  @override
  Widget build(BuildContext context) {
    final t = context.t.activities.run;

    return ValueListenableBuilder(
      valueListenable: current,
      builder: (context, index, _) => Row(
        spacing: AppSpaces.sm,
        children: [
          Expanded(
            child: FButton(
              variant: .outline,
              prefix: const Icon(FLucideIcons.chevronLeft),
              onPress: index > 0 ? () => current.value = index - 1 : null,
              child: Text(t.previous),
            ),
          ),
          Expanded(
            child: FButton(
              variant: .outline,
              suffix: const Icon(FLucideIcons.chevronRight),
              onPress: index < count - 1 ? () => current.value = index + 1 : null,
              child: Text(t.next),
            ),
          ),
        ],
      ),
    );
  }
}
