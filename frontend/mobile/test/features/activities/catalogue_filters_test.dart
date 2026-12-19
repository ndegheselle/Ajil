import 'package:ajil/core/range.dart';
import 'package:ajil/features/activities/models/activity.dart';
import 'package:ajil/features/activities/models/catalogue_filters.dart';
import 'package:ajil/features/user/models/user.dart';
import 'package:flutter_test/flutter_test.dart';

const profile = FilterDefaults(ageMin: 6, ageMax: 11, locations: [Location.park, Location.forest]);

void main() {
  group('a quick filter', () {
    test('reads as its name while unset', () {
      expect(quickFilterLabel(const CatalogueFilters(), QuickFilter.age), isA<UnsetFilter>());
    });

    test('reads as the ages its brackets span when they follow one another, in any order', () {
      final label = quickFilterLabel(
        const CatalogueFilters(ageBrackets: [AgeBracket.from14To16, AgeBracket.from11To13]),
        QuickFilter.age,
      );
      expect(
        label,
        isA<RangeFilter>().having(
          (l) => l.range,
          'range',
          isA<BetweenRange>().having((r) => (r.min, r.max), 'ages', (11, 16)),
        ),
      );
    });

    test('reads as a count of brackets with a gap between them', () {
      final label = quickFilterLabel(
        const CatalogueFilters(ageBrackets: [AgeBracket.from3To6, AgeBracket.from11To13]),
        QuickFilter.age,
      );
      expect(label, isA<SomeAgeBrackets>().having((l) => l.count, 'count', 2));
    });

    test('reads as inside or outside, then as the place when one is chosen, and as a count for several', () {
      const outside = CatalogueFilters(placeKind: PlaceKind.outdoor);

      expect(quickFilterLabel(outside, QuickFilter.location), isA<OnePlaceKind>());
      expect(quickFilterLabel(outside.copyWith(locations: [Location.lake]), QuickFilter.location), isA<OneLocation>());
      expect(
        quickFilterLabel(outside.copyWith(locations: [Location.lake, Location.river]), QuickFilter.location),
        isA<SomeLocations>().having((l) => l.count, 'count', 2),
      );
    });
  });

  group('the place', () {
    test('offers the detailed places of the kind chosen only', () {
      expect(locationsOf(PlaceKind.indoor), isNot(contains(Location.forest)));
      expect(locationsOf(PlaceKind.outdoor), contains(Location.forest));
    });

    test('drops the detailed places of the other kind when the kind changes', () {
      const filters = CatalogueFilters(placeKind: PlaceKind.indoor, locations: [Location.house]);

      expect(withPlaceKind(filters, PlaceKind.outdoor).locations, isEmpty);
      expect(withPlaceKind(filters, PlaceKind.indoor).locations, [Location.house]);
    });

    test('drops every detailed place when set back to both', () {
      const filters = CatalogueFilters(placeKind: PlaceKind.outdoor, locations: [Location.park]);
      final both = withPlaceKind(filters, null);

      expect(both.placeKind, isNull);
      expect(both.locations, isEmpty);
    });
  });

  test("a quick filter's reset clears that one and leaves the others", () {
    const filters = CatalogueFilters(
      ageBrackets: [AgeBracket.from6To8],
      participantsMax: 8,
      formats: [ActivityFormat.workshop],
    );
    final reset = withoutQuick(filters, QuickFilter.age);

    expect(isQuickFilterSet(reset, QuickFilter.age), isFalse);
    expect(reset.participantsMax, 8);
    expect(reset.formats, [ActivityFormat.workshop]);
  });

  test("the place's reset clears the detailed places with it", () {
    const filters = CatalogueFilters(placeKind: PlaceKind.outdoor, locations: [Location.park]);
    final reset = withoutQuick(filters, QuickFilter.location);

    expect(reset.placeKind, isNull);
    expect(reset.locations, isEmpty);
  });

  test('counts a range or a list once, however much of it is chosen', () {
    const filters = CatalogueFilters(
      ageBrackets: [AgeBracket.from3To6, AgeBracket.from6To8],
      placeKind: PlaceKind.outdoor,
      locations: [Location.park, Location.lake],
      formats: [ActivityFormat.smallGame, ActivityFormat.bigGame],
      childrenPace: ChildrenPace.calm,
    );
    expect(activeFilterCount(filters), 4);
  });

  group('the profile', () {
    test('sets the quick filters and leaves the others as they are', () {
      final filters = withProfile(const CatalogueFilters(formats: [ActivityFormat.workshop]), profile);

      expect(filters.ageBrackets, [AgeBracket.from6To8, AgeBracket.from8To11]);
      expect(filters.placeKind, PlaceKind.outdoor);
      expect(filters.locations, [Location.park, Location.forest]);
      expect(filters.formats, [ActivityFormat.workshop]);
    });

    test('reads on while the quick filters match it, places compared as a set', () {
      const reordered = CatalogueFilters(
        ageBrackets: [AgeBracket.from8To11, AgeBracket.from6To8],
        placeKind: PlaceKind.outdoor,
        locations: [Location.forest, Location.park],
      );

      expect(matchesProfile(reordered, profile), isTrue);
      expect(matchesProfile(reordered.copyWith(ageBrackets: [AgeBracket.from6To8]), profile), isFalse);
    });

    test('is never applied when empty', () {
      expect(matchesProfile(const CatalogueFilters(), const FilterDefaults()), isFalse);
    });

    test('sets the brackets its ages share more than a bound with', () {
      List<AgeBracket> bracketsOf(int? min, int? max) => profileAgeBrackets(FilterDefaults(ageMin: min, ageMax: max));

      expect(bracketsOf(7, 10), [AgeBracket.from6To8, AgeBracket.from8To11]);
      expect(bracketsOf(12, null), [AgeBracket.from11To13, AgeBracket.from14To16]);
      expect(bracketsOf(null, 4), [AgeBracket.from3To6]);
      expect(bracketsOf(null, null), isEmpty);
    });

    test('with one age sets every bracket holding it', () {
      expect(profileAgeBrackets(const FilterDefaults(ageMin: 6, ageMax: 6)), [
        AgeBracket.from3To6,
        AgeBracket.from6To8,
      ]);
    });

    test('with ages in no bracket has nothing to apply', () {
      expect(isProfileEmpty(const FilterDefaults(ageMin: 17, ageMax: 18)), isTrue);
    });

    test('with places both inside and outside sets neither, nor any place', () {
      const mixed = FilterDefaults(ageMin: 6, locations: [Location.house, Location.park]);
      final filters = withProfile(const CatalogueFilters(), mixed);

      expect(filters.placeKind, isNull);
      expect(filters.locations, isEmpty);
      expect(matchesProfile(filters, mixed), isTrue);
    });

    test('with only places both inside and outside has nothing to apply', () {
      expect(isProfileEmpty(const FilterDefaults(locations: [Location.house, Location.park])), isTrue);
    });

    test('turned off clears the quick filters only', () {
      final filters = withoutProfile(withProfile(const CatalogueFilters(formats: [ActivityFormat.workshop]), profile));

      expect(isQuickFilterSet(filters, QuickFilter.age), isFalse);
      expect(isQuickFilterSet(filters, QuickFilter.location), isFalse);
      expect(filters.locations, isEmpty);
      expect(filters.formats, [ActivityFormat.workshop]);
    });
  });
}
