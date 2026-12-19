import 'package:ajil/backend/pocketbase/filters.dart';
import 'package:ajil/features/activities/api/activity_mapper.dart';
import 'package:ajil/features/activities/models/activity.dart';
import 'package:ajil/features/activities/models/catalogue_filters.dart';
import 'package:ajil/features/activities/models/step.dart';
import 'package:ajil/features/user/models/user.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_crud.dart';

const mapper = ActivityMapper();

ActivityData read(Map<String, dynamic> payload) => mapper.toEntity({'id': 'a1', ...payload}, const FakeFiles());

void main() {
  group('reading an activity', () {
    test('asks for every nested relation its steps, materials and workshops need', () {
      expect(
        mapper.relations,
        containsAll([
          'steps',
          'steps.materials',
          'steps.materials.material',
          'steps.resources',
          'steps.tips',
          'steps.workshops',
          'materials.material',
          'workshops.materials.material',
          'documents',
          'theme_tags',
          'safety_instructions',
        ]),
      );
    });

    test('groups the flat columns by family, choices read from the backend spelling', () {
      final activity = read({
        'format': 'BIG_GAME',
        'children_pace': 'DYNAMIC',
        'practices': ['MANUAL_CREATION', 'MUSIC'],
        'locations': ['PARK', 'FOREST'],
        'indoor': true,
        'recommended_hosts_numbers': 2,
      });

      expect(activity.classification.format, ActivityFormat.bigGame);
      expect(activity.audience.childrenPace, ChildrenPace.dynamic);
      expect(activity.classification.practices, [ActivityPractice.manualCreation, ActivityPractice.music]);
      expect(activity.place.locations, [Location.park, Location.forest]);
      expect(activity.place.indoor, isTrue);
      expect(activity.supervision.hostsRequired, 2);
    });

    test('reads an unset choice, and one this version does not know, as none', () {
      final activity = read({
        'format': '',
        'children_pace': 'FRANTIC',
        'seasons': ['SUMMER', 'MONSOON'],
      });

      expect(activity.classification.format, isNull);
      expect(activity.audience.childrenPace, isNull);
      expect(activity.place.seasons, [Season.summer]);
    });

    test('reads a stored 0 as an unset range end', () {
      final activity = read({'age_min': 6, 'age_max': 0, 'participants_min': 0});

      expect(activity.audience.ageMin, 6);
      expect(activity.audience.ageMax, isNull);
      expect(activity.audience.participantsMin, isNull);
    });

    test('inlines expanded relations down to the file urls, and reads an unexpanded one as empty', () {
      final activity = read({
        'steps': ['s1'],
        'theme_tags': ['t1'],
        'expand': {
          'steps': [
            {
              'id': 's1',
              'kind': 'PREPARE',
              'duration': 15,
              'resources': ['r1'],
              'expand': {
                'resources': [
                  {'id': 'r1', 'name': 'Indices', 'file': 'indices.png'},
                ],
                'materials': [
                  {
                    'id': 'm1',
                    'quantity': 'un par équipe',
                    'expand': {
                      'material': {'id': 'c1', 'name': 'Foulard', 'management': 'BORROWED'},
                    },
                  },
                ],
              },
            },
          ],
        },
      });

      final step = activity.steps.single;
      expect(step.kind, StepKind.prepare);
      expect(step.resources.single.url, 'files/r1/indices.png');
      expect(step.materials.single.name, 'Foulard');
      expect(step.materials.single.management, MaterialManagement.borrowed);
      expect(step.materials.single.quantity, 'un par équipe');
      expect(activity.classification.themes, isEmpty, reason: 'theme_tags holds ids but was not expanded');
    });

    test('reads the cover as its url, and no cover as no url', () {
      expect(read({'id': 'a1', 'visual': 'cover.png'}).visualUrl, 'files/a1/cover.png');
      expect(read({'id': 'a1', 'visual': ''}).visualUrl, isEmpty);
    });

    test('reads a step\'s picture as its url, its own advice, and the time to gather the material', () {
      final activity = read({
        'gather_duration': 30,
        'expand': {
          'steps': [
            {'id': 's1', 'kind': 'CUSTOM', 'visual': 'lancer.png', 'advice': '<p>Renvoyer lettre par lettre.</p>'},
            {'id': 's2', 'kind': 'CUSTOM', 'visual': ''},
          ],
        },
      });

      expect(activity.gatherDuration, 30);
      expect(activity.steps.first.visualUrl, 'files/s1/lancer.png');
      expect(activity.steps.first.advice, '<p>Renvoyer lettre par lettre.</p>');
      expect(activity.steps.last.visualUrl, isEmpty);
    });

    test("reads a step's actions as text only, trimmed, and none when the column holds no list", () {
      final activity = read({
        'expand': {
          'steps': [
            {
              'id': 's1',
              'kind': 'CUSTOM',
              'actions': [' Cacher le coffre ', '', '   ', 3, null, 'Allumer les lampes'],
            },
            // A step written before the column existed holds null.
            {'id': 's2', 'kind': 'CUSTOM', 'actions': null},
            {
              'id': 's3',
              'kind': 'CUSTOM',
              'actions': {'first': 'Cacher le coffre'},
            },
          ],
        },
      });

      expect(activity.steps[0].actions, ['Cacher le coffre', 'Allumer les lampes']);
      expect(activity.steps[1].actions, isEmpty);
      expect(activity.steps[2].actions, isEmpty);
    });
  });

  group('the catalogue filter', () {
    String expression(CatalogueFilters filters, [String search = '']) =>
        filterExpressionOf(catalogueFilterOf(filters, search));

    test('filters on nothing when nothing is chosen or searched', () {
      expect(expression(const CatalogueFilters(), '  '), isEmpty);
    });

    test('keeps an activity whose ages overlap any bracket chosen, an unset upper age being no limit', () {
      expect(
        expression(const CatalogueFilters(ageBrackets: [AgeBracket.from3To6, AgeBracket.from8To11])),
        '(((age_max>=3 || age_max=0) && age_min<=6) || ((age_max>=8 || age_max=0) && age_min<=11))',
      );
    });

    test('compares a multiple select value by value, and any one chosen is enough', () {
      expect(
        expression(const CatalogueFilters(locations: [Location.park, Location.forest])),
        "(locations:each?='PARK' || locations:each?='FOREST')",
      );
    });

    test('keeps the activities inside, or outside, as chosen', () {
      expect(expression(const CatalogueFilters(placeKind: PlaceKind.indoor)), 'indoor=true');
      expect(
        expression(const CatalogueFilters(placeKind: PlaceKind.outdoor, locations: [Location.lake])),
        "outdoor=true && locations:each?='LAKE'",
      );
    });

    test("keeps the children's pace chosen, and every pace for Tous", () {
      expect(expression(const CatalogueFilters(childrenPace: ChildrenPace.calm)), "children_pace='CALM'");
      expect(expression(const CatalogueFilters()), isEmpty);
    });

    test('searches the name and the description', () {
      expect(expression(const CatalogueFilters(), 'remède'), "(name~'remède' || description~'remède')");
    });
  });
}
