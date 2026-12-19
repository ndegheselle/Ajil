import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

/// Which layout the screen gets. The one place that reads the screen's width:
/// `tool/check_architecture.dart` fails on a read anywhere else.
extension ScreenLayout on BuildContext {
  /// From forui's `lg` (1024, Tailwind's): the tabs move to a sidebar and the screens beside it.
  /// A tablet held upright stays below it, with the phone's layout.
  bool get isWide => MediaQuery.sizeOf(this).width >= theme.breakpoints.lg;
}
