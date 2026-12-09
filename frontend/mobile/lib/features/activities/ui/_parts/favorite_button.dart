import 'package:ajil/features/activities/models/activity.dart';
import 'package:ajil/features/activities/state/favorites.dart';
import 'package:ajil/ui/async/run_action.dart';
import 'package:ajil/ui/i18n/strings.g.dart';
import 'package:ajil/ui/overlays/toast.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';

/// Adds the activity to the favorites, or takes it off, and says so. The toast for a removal
/// offers to take it back, with no toast of its own: the user is undoing, not adding.
Future<void> toggleFavorite(BuildContext context, WidgetRef ref, ActivityData activity) async {
  final t = context.t.activities.favorites;
  final notifier = ref.read(favoritesProvider.notifier);

  final change = await runAction(context, () => notifier.toggle(activity));
  if (change == null || !context.mounted) return;

  if (change == FavoriteChange.added) {
    showAppToast(context, title: t.added);
    return;
  }
  showAppToast(
    context,
    title: t.removed,
    actionLabel: t.undo,
    onAction: () => runAction(context, () => notifier.add(activity)),
  );
}

/// The heart on a card.
class FavoriteButton extends ConsumerWidget {
  const FavoriteButton({super.key, required this.activity});

  final ActivityData activity;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(favoritesProvider);
    final favorite = ref.read(favoritesProvider.notifier).isFavorite(activity.id);
    final t = context.t.activities.actions;

    return FButton.icon(
      variant: .secondary,
      semanticsLabel: favorite ? t.saved : context.t.ui.actions.save,
      onPress: () => toggleFavorite(context, ref, activity),
      child: favorite ? _FilledHeart(color: context.theme.colors.destructive) : const Icon(FLucideIcons.heart),
    );
  }
}

/// Lucide's heart, filled: Lucide draws outlines only. Sized like the icons around it.
class _FilledHeart extends StatelessWidget {
  const _FilledHeart({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: IconTheme.of(context).size ?? 24,
    child: CustomPaint(painter: _HeartPainter(color)),
  );
}

class _HeartPainter extends CustomPainter {
  const _HeartPainter(this.color);

  final Color color;

  /// `heart.svg` of Lucide 1.47 — the version `forui_lucide` ships — on its 24 × 24 grid.
  static final _heart = Path()
    ..moveTo(2, 9.5)
    ..arcToPoint(const Offset(11.591, 5.824), radius: const Radius.circular(5.5))
    ..arcToPoint(const Offset(12.409, 5.824), radius: const Radius.circular(0.56), clockwise: false)
    ..arcToPoint(const Offset(22, 9.5), radius: const Radius.circular(5.5))
    ..cubicTo(22, 11.79, 20.5, 13.5, 19, 15)
    ..lineTo(13.508, 20.313)
    ..arcToPoint(const Offset(10.508, 20.332), radius: const Radius.circular(2))
    ..lineTo(5, 15)
    ..cubicTo(3.5, 13.5, 2, 11.8, 2, 9.5)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    // Filled, then stroked as the outline icon is, so both have the same edge.
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..strokeJoin = StrokeJoin.round;
    canvas
      ..drawPath(_heart, paint..style = PaintingStyle.fill)
      ..drawPath(_heart, paint..style = PaintingStyle.stroke);
  }

  @override
  bool shouldRepaint(_HeartPainter oldDelegate) => oldDelegate.color != color;
}
