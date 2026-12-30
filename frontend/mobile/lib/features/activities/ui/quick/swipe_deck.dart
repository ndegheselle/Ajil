import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

/// Which way the top card leaves.
enum _Way { next, previous }

/// A card on a small stack: swiped to the left it gives way to the next one, to the right to the
/// previous one. A way that leads nowhere springs back.
class SwipeDeck extends StatefulWidget {
  const SwipeDeck({super.key, required this.builder, this.onNext, this.onPrevious});

  /// The top card. [next] plays the swipe, for a button doing the same.
  final Widget Function(BuildContext context, VoidCallback? next) builder;

  /// Null when there is no other card that way.
  final VoidCallback? onNext;
  final VoidCallback? onPrevious;

  @override
  State<SwipeDeck> createState() => _SwipeDeckState();
}

class _SwipeDeckState extends State<SwipeDeck> with SingleTickerProviderStateMixin {
  /// How far across, or how fast, a drag has to go to count.
  static const _threshold = 0.25;
  static const _flick = 700.0;
  static const _duration = Duration(milliseconds: 220);

  /// The top card's offset, in card widths.
  late final _offset = AnimationController.unbounded(vsync: this);
  double _width = 1;
  bool _leaving = false;

  @override
  void dispose() {
    _offset.dispose();
    super.dispose();
  }

  VoidCallback? _actionOf(_Way way) => way == _Way.next ? widget.onNext : widget.onPrevious;

  Future<void> _leave(_Way way) async {
    final action = _actionOf(way);
    if (action == null || _leaving) return;

    _leaving = true;
    if (!MediaQuery.disableAnimationsOf(context)) {
      await _offset.animateTo(way == _Way.next ? -1.3 : 1.3, duration: _duration, curve: Curves.easeIn);
    }
    if (!mounted) return;
    _offset.value = 0;
    _leaving = false;
    action();
  }

  void _springBack() => _offset.animateTo(0, duration: _duration, curve: Curves.easeOutBack);

  void _dragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    final far = _offset.value.abs() > _threshold;
    if (!far && velocity.abs() < _flick) return _springBack();

    final way = (far ? _offset.value : velocity) < 0 ? _Way.next : _Way.previous;
    if (_actionOf(way) == null) return _springBack();
    _leave(way);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _width = constraints.maxWidth;

        return GestureDetector(
          onHorizontalDragUpdate: (details) {
            if (!_leaving) _offset.value += details.delta.dx / _width;
          },
          onHorizontalDragEnd: _dragEnd,
          onHorizontalDragCancel: _springBack,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // The cards under it, there only to say there are others.
              if (widget.onNext != null) ...const [_Blank(angle: -0.06), _Blank(angle: 0.05)],
              AnimatedBuilder(
                animation: _offset,
                builder: (context, child) => Transform.translate(
                  offset: Offset(_offset.value * _width, 0),
                  child: Transform.rotate(angle: _offset.value * pi / 24, child: child),
                ),
                child: widget.builder(context, widget.onNext == null ? null : () => _leave(_Way.next)),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Blank extends StatelessWidget {
  const _Blank({required this.angle});

  final double angle;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;

    return ExcludeSemantics(
      child: Transform.rotate(
        angle: angle,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: theme.colors.secondary,
            border: Border.all(color: theme.colors.border, width: theme.style.borderWidth),
            borderRadius: theme.style.borderRadius.xl,
          ),
        ),
      ),
    );
  }
}
