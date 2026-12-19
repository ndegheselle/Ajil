/// What the catalogue is filtered on, and the rules of its quick filters and of the profile.
library;

import 'package:ajil/core/range.dart';
import 'package:ajil/features/activities/models/activity.dart';
import 'package:ajil/features/user/models/user.dart';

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
/// profile holds defaults for; the rest are only in the full sheet. A null bound is unset.
///
/// The place is [placeKind], null for both, and the detailed [locations] under it: there are
/// none while it is null, and only ones of that kind once it is set — [withPlaceKind] keeps it so.
class CatalogueFilters {
  const CatalogueFilters({
    this.ageMin,
    this.ageMax,
    this.participantsMin,
    this.participantsMax,
    this.placeKind,
    this.locations = const [],
    this.formats = const [],
    this.practices = const [],
    this.childrenPace,
  });

  final int? ageMin;
  final int? ageMax;
  final int? participantsMin;
  final int? participantsMax;
  final PlaceKind? placeKind;
  final List<Location> locations;
  final List<ActivityFormat> formats;
  final List<ActivityPractice> practices;
  final ChildrenPace? childrenPace;

  CatalogueFilters copyWith({
    int? Function()? ageMin,
    int? Function()? ageMax,
    int? Function()? participantsMin,
    int? Function()? participantsMax,
    PlaceKind? Function()? placeKind,
    List<Location>? locations,
    List<ActivityFormat>? formats,
    List<ActivityPractice>? practices,
    ChildrenPace? Function()? childrenPace,
  }) {
    return CatalogueFilters(
      ageMin: ageMin != null ? ageMin() : this.ageMin,
      ageMax: ageMax != null ? ageMax() : this.ageMax,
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
  QuickFilter.age => filters.ageMin != null || filters.ageMax != null,
  QuickFilter.participants => filters.participantsMin != null || filters.participantsMax != null,
  QuickFilter.location => filters.placeKind != null,
};

/// [filters] with [quick] cleared, as its own *Réinitialiser* leaves them; the others untouched.
CatalogueFilters withoutQuick(CatalogueFilters filters, QuickFilter quick) => switch (quick) {
  QuickFilter.age => filters.copyWith(ageMin: () => null, ageMax: () => null),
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
    QuickFilter.age => RangeFilter(quick, RangeLabel.of(filters.ageMin, filters.ageMax)),
    QuickFilter.participants => RangeFilter(quick, RangeLabel.of(filters.participantsMin, filters.participantsMax)),
    QuickFilter.location => switch (filters.locations) {
      [] => OnePlaceKind(filters.placeKind!),
      [final location] => OneLocation(location),
      final locations => SomeLocations(locations.length),
    },
  };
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

/// A profile with nothing the quick filters can take has nothing to apply: no ages, no number of
/// children, and no places, or places both inside and outside.
bool isProfileEmpty(FilterDefaults? defaults) =>
    defaults == null ||
    (defaults.ageMin == null &&
        defaults.ageMax == null &&
        defaults.participantsMin == null &&
        defaults.participantsMax == null &&
        profilePlaceKind(defaults) == null);

/// The quick filters set to the profile's defaults; the others left as they are.
CatalogueFilters withProfile(CatalogueFilters filters, FilterDefaults defaults) {
  final kind = profilePlaceKind(defaults);

  return filters.copyWith(
    ageMin: () => defaults.ageMin,
    ageMax: () => defaults.ageMax,
    participantsMin: () => defaults.participantsMin,
    participantsMax: () => defaults.participantsMax,
    placeKind: () => kind,
    locations: kind == null ? const [] : [...defaults.locations],
  );
}

/// The quick filters cleared, as turning the profile off leaves them.
CatalogueFilters withoutProfile(CatalogueFilters filters) => QuickFilter.values.fold(filters, withoutQuick);

/// Whether the quick filters are the profile's, so the toggle reads on. Places are compared as a
/// set: picking them in another order is the same choice. An empty profile is never applied.
bool matchesProfile(CatalogueFilters filters, FilterDefaults? defaults) {
  if (defaults == null || isProfileEmpty(defaults)) return false;
  final profiled = withProfile(const CatalogueFilters(), defaults);

  return filters.ageMin == profiled.ageMin &&
      filters.ageMax == profiled.ageMax &&
      filters.participantsMin == profiled.participantsMin &&
      filters.participantsMax == profiled.participantsMax &&
      filters.placeKind == profiled.placeKind &&
      filters.locations.length == profiled.locations.length &&
      profiled.locations.every(filters.locations.contains);
}
