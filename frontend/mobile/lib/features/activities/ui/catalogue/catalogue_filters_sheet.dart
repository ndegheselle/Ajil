import 'package:ajil/core/range.dart';
import 'package:ajil/features/activities/models/activity.dart';
import 'package:ajil/features/activities/models/catalogue_filters.dart';
import 'package:ajil/features/activities/state/catalogue.dart';
import 'package:ajil/features/user/models/user.dart';
import 'package:ajil/features/user/ui/me/prefs/filter_defaults_fields.dart';
import 'package:ajil/ui/i18n/strings.g.dart';
import 'package:ajil/ui/inputs/fields.dart';
import 'package:ajil/ui/inputs/pills.dart';
import 'package:ajil/ui/inputs/range_field.dart';
import 'package:ajil/ui/overlays/sheet.dart';
import 'package:ajil/ui/theme/text.dart';
import 'package:ajil/ui/theme/tokens.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';

/// A range with its unit: "8–11 ans", "Jusqu'à 6 enfants".
String quickRangeText(Translations t, QuickFilter quick, RangeLabel range) {
  final age = t.activities.filters.age;
  final children = t.activities.filters.participants;
  final isAge = quick == QuickFilter.age;

  return switch (range) {
    AnyRange() => t.ui.range.any,
    FromRange(:final min) => isAge ? age.from(min: min) : children.from(min: min),
    UpToRange(:final max) => isAge ? age.upTo(max: max) : children.upTo(max: max),
    ExactRange(:final value) => isAge ? age.exactly(min: value) : children.exactly(min: value),
    BetweenRange(:final min, :final max) =>
      isAge ? age.between(min: min, max: max) : children.between(min: min, max: max),
  };
}

String placeKindText(Translations t, PlaceKind kind) => switch (kind) {
  PlaceKind.indoor => t.activities.fields.indoor,
  PlaceKind.outdoor => t.activities.fields.outdoor,
};

/// What a quick filter's pill reads.
String quickFilterText(Translations t, CatalogueFilters filters, QuickFilter quick) =>
    switch (quickFilterLabel(filters, quick)) {
      UnsetFilter(:final quick) => t.activities.filters.quick[quick.name]!,
      RangeFilter(:final quick, :final range) => quickRangeText(t, quick, range),
      SomeAgeBrackets(:final count) => t.activities.filters.ageBrackets(count: count),
      OnePlaceKind(:final kind) => placeKindText(t, kind),
    };

/// Opens the filters on a copy of [applied]: *Appliquer* resolves to the edited copy, closing the
/// sheet any other way to null, leaving what is applied as it was. [only] shows one quick filter
/// alone, whose *Réinitialiser* clears it only; without it, every filter shows, with the profile
/// toggle, and *Réinitialiser* clears them all.
Future<CatalogueFilters?> showCatalogueFilters(
  BuildContext context, {
  required CatalogueFilters applied,
  required FilterDefaults? defaults,
  QuickFilter? only,
}) {
  final t = context.t.activities.filters;
  // Shared by the scrolling filters and the buttons pinned under them, which the sheet builds apart.
  final draft = ValueNotifier(applied);
  void edit(CatalogueFilters filters) => draft.value = filters;

  return showAppSheet<CatalogueFilters>(
    context,
    title: only == null ? t.title : t.quick[only.name]!,
    builder: (_) => ValueListenableBuilder(
      valueListenable: draft,
      builder: (_, value, _) => _Filters(draft: value, defaults: defaults, only: only, onChanged: edit),
    ),
    actionsBuilder: (sheetContext) => ValueListenableBuilder(
      valueListenable: draft,
      builder: (_, value, _) => _FiltersActions(
        draft: value,
        only: only,
        onChanged: edit,
        onApply: () => Navigator.of(sheetContext).pop(value),
      ),
    ),
  ).whenComplete(draft.dispose);
}

class _Filters extends StatelessWidget {
  const _Filters({required this.draft, required this.defaults, required this.only, required this.onChanged});

  final CatalogueFilters draft;
  final FilterDefaults? defaults;
  final QuickFilter? only;
  final ValueChanged<CatalogueFilters> onChanged;

  bool _shows(QuickFilter quick) => only == null || only == quick;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final all = only == null;
    final defaults = this.defaults;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpaces.xl,
      children: [
        if (all) _ProfileToggle(draft: draft, defaults: defaults, onChanged: onChanged),
        if (_shows(QuickFilter.age))
          _Choices(
            label: all ? t.activities.filters.quick['age']! : '',
            values: AgeBracket.values,
            chosen: draft.ageBrackets,
            labelOf: (bracket) => t.activities.filters.age.between(min: bracket.min, max: bracket.max),
            onChanged: (brackets) => onChanged(draft.copyWith(ageBrackets: brackets)),
          ),
        if (_shows(QuickFilter.participants))
          RangeField(
            label: all ? t.activities.filters.quick['participants'] : null,
            bounds: participantsBounds,
            min: draft.participantsMin,
            max: draft.participantsMax,
            describe: (range) => quickRangeText(t, QuickFilter.participants, range),
            onChanged: (min, max) => onChanged(draft.copyWith(participantsMin: () => min, participantsMax: () => max)),
          ),
        if (_shows(QuickFilter.location))
          _EitherOr(
            label: all ? t.activities.filters.quick['location']! : '',
            values: PlaceKind.values,
            chosen: draft.placeKind,
            labelOf: (kind) => placeKindText(t, kind),
            onChanged: (kind) => onChanged(draft.copyWith(placeKind: () => kind)),
          ),
        if (all) ...[
          _Choices(
            label: t.activities.fields.format,
            values: ActivityFormat.values,
            chosen: draft.formats,
            labelOf: (format) => t.activities.format[format.name]!,
            onChanged: (formats) => onChanged(draft.copyWith(formats: formats)),
          ),
          _ThemeChoices(
            chosen: draft.themes,
            onChanged: (themes) => onChanged(draft.copyWith(themes: themes)),
          ),
          _EitherOr(
            label: t.activities.fields.childrenPace,
            values: ChildrenPace.values,
            chosen: draft.childrenPace,
            labelOf: (pace) => t.activities.childrenPace[pace.name]!,
            onChanged: (pace) => onChanged(draft.copyWith(childrenPace: () => pace)),
          ),
        ],
      ],
    );
  }
}

/// *Réinitialiser* and *Appliquer*. Under one quick filter, *Réinitialiser* clears that one.
class _FiltersActions extends StatelessWidget {
  const _FiltersActions({required this.draft, required this.only, required this.onChanged, required this.onApply});

  final CatalogueFilters draft;
  final QuickFilter? only;
  final ValueChanged<CatalogueFilters> onChanged;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    final t = context.t.ui.actions;
    final only = this.only;
    final canReset = only == null ? activeFilterCount(draft) > 0 : isQuickFilterSet(draft, only);

    return Row(
      spacing: AppSpaces.sm,
      children: [
        Expanded(
          child: FButton(
            variant: .outline,
            size: .lg,
            onPress: canReset
                ? () => onChanged(only == null ? const CatalogueFilters() : withoutQuick(draft, only))
                : null,
            child: Text(t.reset),
          ),
        ),
        Expanded(
          child: FButton(size: .lg, onPress: onApply, child: Text(t.apply)),
        ),
      ],
    );
  }
}

/// The themes, as [_Choices]: they come from the backend, so nothing shows until they are read.
class _ThemeChoices extends ConsumerWidget {
  const _ThemeChoices({required this.chosen, required this.onChanged});

  final List<String> chosen;
  final ValueChanged<List<String>> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themes = ref.watch(themesProvider).value ?? const [];
    if (themes.isEmpty) return const SizedBox.shrink();

    final names = {for (final theme in themes) theme.id: theme.name};
    return _Choices(
      label: context.t.activities.fields.themes,
      values: [for (final theme in themes) theme.id],
      chosen: chosen,
      labelOf: (id) => names[id] ?? '',
      onChanged: onChanged,
    );
  }
}

/// Any number of values of one list, as pills. [label] empty shows the pills alone.
class _Choices<T> extends StatelessWidget {
  const _Choices({
    required this.label,
    required this.values,
    required this.chosen,
    required this.labelOf,
    required this.onChanged,
  });

  final String label;
  final List<T> values;
  final List<T> chosen;
  final String Function(T value) labelOf;
  final ValueChanged<List<T>> onChanged;

  @override
  Widget build(BuildContext context) {
    final pills = MultiPills(
      values: values,
      selected: chosen.toSet(),
      labelOf: labelOf,
      onToggled: (value) => onChanged(toggled(chosen, value)),
    );
    return label.isEmpty ? pills : LabeledField(label: label, child: pills);
  }
}

/// One of two values, or both: *Tous* first, then the two, exactly one of the three chosen. A
/// null [chosen] is both. [label] empty shows the pills alone.
class _EitherOr<T extends Enum> extends StatelessWidget {
  const _EitherOr({
    required this.label,
    required this.values,
    required this.chosen,
    required this.labelOf,
    required this.onChanged,
  });

  final String label;
  final List<T> values;
  final T? chosen;
  final String Function(T value) labelOf;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    final both = context.t.activities.filters.both;
    final pills = ChoicePills<T?>(
      values: [null, ...values],
      selected: chosen,
      labelOf: (value) => value == null ? both : labelOf(value),
      onSelected: onChanged,
    );
    return label.isEmpty ? pills : LabeledField(label: label, child: pills);
  }
}

/// *Appliquer mon profil*: sets the quick filters to the preferences' defaults, or clears them.
/// Reads on while they still match.
class _ProfileToggle extends StatelessWidget {
  const _ProfileToggle({required this.draft, required this.defaults, required this.onChanged});

  final CatalogueFilters draft;
  final FilterDefaults? defaults;
  final ValueChanged<CatalogueFilters> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.t.activities.filters.profile;
    final defaults = this.defaults;
    final hasProfile = !isProfileEmpty(defaults);

    return FTile(
      title: Text(t.title, style: context.labelText),
      subtitle: Text(hasProfile ? t.help : t.empty, style: context.captionText),
      suffix: FSwitch(
        value: matchesProfile(draft, defaults),
        enabled: hasProfile,
        semanticsLabel: t.title,
        onChange: (on) {
          if (defaults == null) return;
          onChanged(on ? withProfile(draft, defaults) : withoutProfile(draft));
        },
      ),
    );
  }
}
