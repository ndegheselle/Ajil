import 'package:ajil/core/range.dart';
import 'package:ajil/features/user/models/user.dart';
import 'package:ajil/ui/i18n/strings.g.dart';
import 'package:ajil/ui/inputs/fields.dart';
import 'package:ajil/ui/inputs/range_field.dart';
import 'package:ajil/ui/theme/tokens.dart';
import 'package:flutter/widgets.dart';

/// How far the ages' slider goes, in years.
const ageBounds = RangeBounds(floor: 0, ceiling: 18);

/// The filter defaults' fields, for the onboarding and the preferences: the ages and the number
/// of children.
class FilterDefaultsFields extends StatelessWidget {
  const FilterDefaultsFields({super.key, required this.defaults, required this.onChanged});

  final FilterDefaults defaults;
  final ValueChanged<FilterDefaults> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.t.user;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpaces.xl,
      children: [
        RangeField(
          label: t.filterDefaults.age,
          bounds: ageBounds,
          min: defaults.ageMin,
          max: defaults.ageMax,
          onChanged: (min, max) => onChanged(defaults.copyWith(ageMin: () => min, ageMax: () => max)),
        ),
        LabeledField(
          label: t.filterDefaults.participants,
          child: CountField(
            value: defaults.participants,
            semanticsLabel: t.filterDefaults.participants,
            onChanged: (count) => onChanged(defaults.copyWith(participants: () => count)),
          ),
        ),
      ],
    );
  }
}
