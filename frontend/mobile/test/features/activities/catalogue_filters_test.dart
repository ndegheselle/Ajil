import 'package:ajil/core/range.dart';
import 'package:ajil/features/activities/models/activity.dart';
import 'package:ajil/features/activities/models/catalogue_filters.dart';
import 'package:ajil/features/user/models/user.dart';
import 'package:flutter_test/flutter_test.dart';

const profile = FilterDefaults(ageMin: 6, ageMax: 11);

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

    test('reads as inside or outside once the place is chosen', () {
      const outside = CatalogueFilters(placeKind: PlaceKind.outdoor);

      expect(quickFilterLabel(outside, QuickFilter.location), isA<OnePlaceKind>());
    });
  });

  test("a quick filter's reset clears that one and leaves the others", () {
    const filters = CatalogueFilters(
      ageBrackets: [AgeBracket.from6To8],
      participants: 8,
      formats: [ActivityFormat.workshop],
    );
    final reset = withoutQuick(filters, QuickFilter.age);

    expect(isQuickFilterSet(reset, QuickFilter.age), isFalse);
    expect(reset.participants, 8);
    expect(reset.formats, [ActivityFormat.workshop]);
  });

  test('counts a range or a list once, however much of it is chosen', () {
    const filters = CatalogueFilters(
      ageBrackets: [AgeBracket.from3To6, AgeBracket.from6To8],
      placeKind: PlaceKind.outdoor,
      formats: [ActivityFormat.smallGame, ActivityFormat.bigGame],
      childrenPace: ChildrenPace.calm,
    );
    expect(activeFilterCount(filters), 4);
  });

  group('the profile', () {
    test('sets its number of children', () {
      const defaults = FilterDefaults(participants: 8);

      expect(withProfile(const CatalogueFilters(), defaults).participants, 8);
      expect(matchesProfile(const CatalogueFilters(participants: 8), defaults), isTrue);
      expect(matchesProfile(const CatalogueFilters(participants: 9), defaults), isFalse);
    });

    test('sets the quick filters and leaves the others as they are', () {
      final filters = withProfile(const CatalogueFilters(formats: [ActivityFormat.workshop]), profile);

      expect(filters.ageBrackets, [AgeBracket.from6To8, AgeBracket.from8To11]);
      expect(filters.formats, [ActivityFormat.workshop]);
    });

    test('reads on while its quick filters match it, brackets compared as a set, whatever the place', () {
      const reordered = CatalogueFilters(
        ageBrackets: [AgeBracket.from8To11, AgeBracket.from6To8],
        placeKind: PlaceKind.outdoor,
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

    test('turned off clears its quick filters only, and leaves the place', () {
      const outside = CatalogueFilters(placeKind: PlaceKind.outdoor, formats: [ActivityFormat.workshop]);
      final filters = withoutProfile(withProfile(outside, profile));

      expect(isQuickFilterSet(filters, QuickFilter.age), isFalse);
      expect(filters.placeKind, PlaceKind.outdoor);
      expect(filters.formats, [ActivityFormat.workshop]);
    });
  });
}
