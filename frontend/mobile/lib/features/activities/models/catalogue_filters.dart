/// What the catalogue is filtered on, and the rules of its quick filters and of the profile.
library;

import 'package:ajil/core/range.dart';
import 'package:ajil/features/activities/models/activity.dart';
import 'package:ajil/features/user/models/user.dart';

/// The ages the catalogue filters on, as fixed brackets. Neighbours share their bound: 6 is in
/// both *3–6* and *6–8*.
enum AgeBracket {
  from3To6(3, 6),
  from6To8(6, 8),
  from8To11(8, 11),
  from11To13(11, 13),
  from14To16(14, 16);

  const AgeBracket(this.min, this.max);

  final int min;
  final int max;
}

/// Inside or outside: what the place's quick filter chooses, and what lists the detailed places.
enum PlaceKind { indoor, outdoor }

/// Which of the two a detailed place is. Every place is one or the other.
PlaceKind placeKindOf(Location location) => switch (location) {
  Location.house || Location.car || Location.pool || Location.bath || Location.meal => PlaceKind.indoor,
  Location.park ||
  Location.balcony ||
  Location.city ||
  Location.campaign ||
  Location.forest ||
  Location.mountain ||
  Location.lake ||
  Location.river => PlaceKind.outdoor,
};

/// The detailed places offered once [kind] is chosen, in their usual order.
List<Location> locationsOf(PlaceKind kind) => [
  for (final location in Location.values)
    if (placeKindOf(location) == kind) location,
];

/// The age, the number of children and the place are the quick filters, the ones the user's
/// profile holds defaults for; the rest are only in the full sheet. A null bound is unset, and
/// no age bracket is every age.
///
/// The place is [placeKind], null for both, and the detailed [locations] under it: there are
/// none while it is null, and only ones of that kind once it is set — [withPlaceKind] keeps it so.
class CatalogueFilters {
  const CatalogueFilters({
    this.ageBrackets = const [],
    this.participantsMin,
    this.participantsMax,
    this.placeKind,
    this.locations = const [],
    this.formats = const [],
    this.practices = const [],
    this.childrenPace,
  });

  final List<AgeBracket> ageBrackets;
  final int? participantsMin;
  final int? participantsMax;
  final PlaceKind? placeKind;
  final List<Location> locations;
  final List<ActivityFormat> formats;
  final List<ActivityPractice> practices;
  final ChildrenPace? childrenPace;

  CatalogueFilters copyWith({
    List<AgeBracket>? ageBrackets,
    int? Function()? participantsMin,
    int? Function()? participantsMax,
    PlaceKind? Function()? placeKind,
    List<Location>? locations,
    List<ActivityFormat>? formats,
    List<ActivityPractice>? practices,
    ChildrenPace? Function()? childrenPace,
  }) {
    return CatalogueFilters(
      ageBrackets: ageBrackets ?? this.ageBrackets,
      participantsMin: participantsMin != null ? participantsMin() : this.participantsMin,
      participantsMax: participantsMax != null ? participantsMax() : this.participantsMax,
      placeKind: placeKind != null ? placeKind() : this.placeKind,
      locations: locations ?? this.locations,
      formats: formats ?? this.formats,
      practices: practices ?? this.practices,
      childrenPace: childrenPace != null ? childrenPace() : this.childrenPace,
    );
  }
}

/// [filters] inside, outside, or both for null. The detailed places that are not of that kind
/// are dropped: they no longer show, so they must not filter either.
CatalogueFilters withPlaceKind(CatalogueFilters filters, PlaceKind? kind) => filters.copyWith(
  placeKind: () => kind,
  locations: kind == null
      ? const []
      : [
          for (final location in filters.locations)
            if (placeKindOf(location) == kind) location,
        ],
);

// ── Quick filters ───────────────────────────────────────────────────────────────────────────

enum QuickFilter { age, participants, location }

bool isQuickFilterSet(CatalogueFilters filters, QuickFilter quick) => switch (quick) {
  QuickFilter.age => filters.ageBrackets.isNotEmpty,
  QuickFilter.participants => filters.participantsMin != null || filters.participantsMax != null,
  QuickFilter.location => filters.placeKind != null,
};

/// [filters] with [quick] cleared, as its own *Réinitialiser* leaves them; the others untouched.
CatalogueFilters withoutQuick(CatalogueFilters filters, QuickFilter quick) => switch (quick) {
  QuickFilter.age => filters.copyWith(ageBrackets: const []),
  QuickFilter.participants => filters.copyWith(participantsMin: () => null, participantsMax: () => null),
  QuickFilter.location => withPlaceKind(filters, null),
};

/// What a quick filter's pill reads: its name while unset, what is chosen once set.
sealed class QuickFilterLabel {
  const QuickFilterLabel();
}

final class UnsetFilter extends QuickFilterLabel {
  const UnsetFilter(this.quick);
  final QuickFilter quick;
}

final class RangeFilter extends QuickFilterLabel {
  const RangeFilter(this.quick, this.range);
  final QuickFilter quick;
  final RangeLabel range;
}

final class SomeAgeBrackets extends QuickFilterLabel {
  const SomeAgeBrackets(this.count);
  final int count;
}

final class OnePlaceKind extends QuickFilterLabel {
  const OnePlaceKind(this.kind);
  final PlaceKind kind;
}

final class OneLocation extends QuickFilterLabel {
  const OneLocation(this.location);
  final Location location;
}

final class SomeLocations extends QuickFilterLabel {
  const SomeLocations(this.count);
  final int count;
}

QuickFilterLabel quickFilterLabel(CatalogueFilters filters, QuickFilter quick) {
  if (!isQuickFilterSet(filters, quick)) return UnsetFilter(quick);

  return switch (quick) {
    QuickFilter.age => _ageLabel(filters.ageBrackets),
    QuickFilter.participants => RangeFilter(quick, RangeLabel.of(filters.participantsMin, filters.participantsMax)),
    QuickFilter.location => switch (filters.locations) {
      [] => OnePlaceKind(filters.placeKind!),
      [final location] => OneLocation(location),
      final locations => SomeLocations(locations.length),
    },
  };
}

/// Brackets that follow one another read as the ages they span, *6–11 ans*; with a gap between
/// them, as a count. 13 then 14 follow one another: there is no age between them.
QuickFilterLabel _ageLabel(List<AgeBracket> chosen) {
  final sorted = [...chosen]..sort((a, b) => a.min.compareTo(b.min));
  final follows = [for (var i = 1; i < sorted.length; i++) sorted[i].min <= sorted[i - 1].max + 1]
      .every((follows) => follows);

  return follows
      ? RangeFilter(QuickFilter.age, RangeLabel.of(sorted.first.min, sorted.last.max))
      : SomeAgeBrackets(sorted.length);
}

/// How many filters are set: a range or a list counts once, however much of it is chosen.
int activeFilterCount(CatalogueFilters filters) {
  final quick = QuickFilter.values.where((filter) => isQuickFilterSet(filters, filter)).length;
  final choices = [filters.formats, filters.practices].where((chosen) => chosen.isNotEmpty).length;
  final pace = filters.childrenPace != null ? 1 : 0;

  return quick + choices + pace;
}

// ── The user's profile ──────────────────────────────────────────────────────────────────────

/// The kind the profile's places are all of, so the catalogue starts inside or outside with
/// them under it. Places of both kinds, or none, give no kind: the place is left at both.
PlaceKind? profilePlaceKind(FilterDefaults defaults) {
  final kinds = {for (final location in defaults.locations) placeKindOf(location)};
  return kinds.length == 1 ? kinds.single : null;
}

/// The brackets the profile's ages fall in: those sharing more than a bound with them, or holding
/// the one age when the profile names just one. A missing bound has no limit on that side; no
/// ages at all give no bracket.
List<AgeBracket> profileAgeBrackets(FilterDefaults defaults) {
  final (min, max) = (defaults.ageMin, defaults.ageMax);
  if (min == null && max == null) return const [];

  return [
    for (final bracket in AgeBracket.values)
      if (min != null && min == max
          ? bracket.min <= min && min <= bracket.max
          : (max == null || bracket.min < max) && (min == null || bracket.max > min))
        bracket,
  ];
}

/// A profile with nothing the quick filters can take has nothing to apply: no ages in any
/// bracket, no number of children, and no places, or places both inside and outside.
bool isProfileEmpty(FilterDefaults? defaults) =>
    defaults == null ||
    (profileAgeBrackets(defaults).isEmpty &&
        defaults.participantsMin == null &&
        defaults.participantsMax == null &&
        profilePlaceKind(defaults) == null);

/// The quick filters set to the profile's defaults; the others left as they are.
CatalogueFilters withProfile(CatalogueFilters filters, FilterDefaults defaults) {
  final kind = profilePlaceKind(defaults);

  return filters.copyWith(
    ageBrackets: profileAgeBrackets(defaults),
    participantsMin: () => defaults.participantsMin,
    participantsMax: () => defaults.participantsMax,
    placeKind: () => kind,
    locations: kind == null ? const [] : [...defaults.locations],
  );
}

/// The quick filters cleared, as turning the profile off leaves them.
CatalogueFilters withoutProfile(CatalogueFilters filters) => QuickFilter.values.fold(filters, withoutQuick);

/// Whether the quick filters are the profile's, so the toggle reads on. Brackets and places are
/// compared as sets: picking them in another order is the same choice. An empty profile is never
/// applied.
bool matchesProfile(CatalogueFilters filters, FilterDefaults? defaults) {
  if (defaults == null || isProfileEmpty(defaults)) return false;
  final profiled = withProfile(const CatalogueFilters(), defaults);

  return _sameSet(filters.ageBrackets, profiled.ageBrackets) &&
      filters.participantsMin == profiled.participantsMin &&
      filters.participantsMax == profiled.participantsMax &&
      filters.placeKind == profiled.placeKind &&
      _sameSet(filters.locations, profiled.locations);
}

bool _sameSet<T>(List<T> a, List<T> b) => a.length == b.length && b.every(a.contains);
