import 'package:ajil/ui/theme/text.dart';
import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

/// A day's number, circled in the primary colour when it is [today], under its [weekday] when
/// given.
class DayNumber extends StatelessWidget {
  const DayNumber({super.key, required this.day, required this.today, this.weekday, this.muted = false});

  final DateTime day;
  final DateTime today;
  final String? weekday;

  /// Greyed, for a day outside the month shown.
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final isToday = day == today;
    final color = isToday ? colors.primaryForeground : (muted ? colors.mutedForeground : colors.foreground);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (weekday case final weekday?) Text(weekday, style: context.captionText, maxLines: 1),
        Container(
          width: 26,
          height: 26,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: isToday ? colors.primary : null, shape: BoxShape.circle),
          child: Text('${day.day}', style: context.labelText.copyWith(color: color)),
        ),
      ],
    );
  }
}
