import 'package:ajil/backend/pocketbase/filters.dart';
import 'package:ajil/features/activities/api/activity_mapper.dart';
import 'package:ajil/features/activities/models/activity.dart';
import 'package:ajil/features/activities/models/catalogue_filters.dart';
import 'package:ajil/features/activities/models/step.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_crud.dart';

const mapper = ActivityMapper();

ActivityData read(Map<String, dynamic> payload) => mapper.toEntity({'id': 'a1', ...payload}, const FakeFiles());

void main() {
  group('reading an activity', () {
    test('asks for the records pointing at it, and every nested relation they need', () {
      expect(
        mapper.relations,
        containsAll([
          'activities_steps_via_activity',
          'activities_steps_via_activity.materials',
          'activities_steps_via_activity.materials.material',
          'activities_steps_via_activity.activities_files_via_step',
          'activities_steps_via_activity.tips',
          'activities_steps_via_activity.workshops',
          'activities_materials_via_activity.material',
          'activities_workshops_via_activity.materials.material',
          'activities_files_via_activity',
          'tags',
          'safety_instructions',
        ]),
      );
    });

    test('groups the flat columns by family, choices read from the backend spelling', () {
      final activity = read({
        'format': 'BIG_GAME',
        'children_pace': 'DYNAMIC',
        'indoor': true,
        'recommended_hosts_numbers': 2,
      });

      expect(activity.classification.format, ActivityFormat.bigGame);
      expect(activity.audience.childrenPace, ChildrenPace.dynamic);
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
        'tags': ['t1'],
        'expand': {
          'activities_steps_via_activity': [
            {
              'id': 's1',
              'kind': 'PREPARE',
              'duration': 15,
              'expand': {
                'activities_files_via_step': [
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
      expect(activity.classification.themes, isEmpty, reason: 'tags holds ids but was not expanded');
    });

    test('reads each tag into the family of its kind', () {
      final activity = read({
        'expand': {
          'tags': [
            {'id': 'g', 'name': 'Coopérer', 'type': 'GOAL'},
            {'id': 't', 'name': 'Cuisine', 'type': 'THEME'},
            {'id': 'u', 'name': 'Pirates', 'type': 'IMAGINARY'},
          ],
        },
      });

      expect([for (final tag in activity.classification.themes) tag.id], ['t']);
      expect([for (final tag in activity.imaginary.universes) tag.id], ['u']);
      expect([for (final tag in activity.pedagogy.goals) tag.id], ['g']);
    });

    test('reads the steps in their order, and the materials, stations and files by name', () {
      final activity = read({
        'expand': {
          'activities_steps_via_activity': [
            {'id': 'second', 'kind': 'CUSTOM', 'order': 1},
            {
              'id': 'first',
              'kind': 'PREPARE',
              'order': 0,
              'expand': {
                'activities_files_via_step': [
                  {'id': 'r1', 'name': 'Plan'},
                  {'id': 'r2', 'name': 'indices'},
                ],
              },
            },
          ],
          'activities_workshops_via_activity': [
            {'id': 'w1', 'name': 'Le laboratoire'},
            {'id': 'w2', 'name': 'La forge'},
          ],
        },
      });

      expect([for (final step in activity.steps) step.id], ['first', 'second']);
      expect([for (final file in activity.steps.first.resources) file.name], ['indices', 'Plan']);
      expect([for (final workshop in activity.workshops) workshop.name], ['La forge', 'Le laboratoire']);
    });

    test('keeps as its documents the files naming no step', () {
      final activity = read({
        'expand': {
          'activities_files_via_activity': [
            {'id': 'f1', 'name': 'Feuille de score', 'step': 's1'},
            {'id': 'f2', 'name': 'Carte', 'step': ''},
          ],
        },
      });

      expect([for (final document in activity.documents) document.name], ['Carte']);
    });

    test('reads the cover as its url, and no cover as no url', () {
      expect(read({'id': 'a1', 'visual': 'cover.png'}).visualUrl, 'files/a1/cover.png');
      expect(read({'id': 'a1', 'visual': ''}).visualUrl, isEmpty);
    });

    test('reads a step\'s picture as its url and its own advice', () {
      final activity = read({
        'expand': {
          'activities_steps_via_activity': [
            {'id': 's1', 'kind': 'CUSTOM', 'visual': 'lancer.png', 'advice': '<p>Renvoyer lettre par lettre.</p>'},
            {'id': 's2', 'kind': 'CUSTOM', 'visual': ''},
          ],
        },
      });

      expect(activity.steps.first.visualUrl, 'files/s1/lancer.png');
      expect(activity.steps.first.advice, '<p>Renvoyer lettre par lettre.</p>');
      expect(activity.steps.last.visualUrl, isEmpty);
    });

    test("reads a step's actions as text only, trimmed, and none when the column holds no list", () {
      final activity = read({
        'expand': {
          'activities_steps_via_activity': [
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

    test('compares the tags one by one, and any one theme chosen is enough', () {
      expect(expression(const CatalogueFilters(themes: ['t1', 't2'])), "(tags:each?='t1' || tags:each?='t2')");
    });

    test('keeps the activities recommended for that many children, a missing bound being no limit', () {
      expect(
        expression(const CatalogueFilters(participants: 12)),
        '(participants_max>=12 || participants_max=0) && participants_min<=12',
      );
    });

    test('keeps the activities needing no more leaders than there are', () {
      expect(expression(const CatalogueFilters(hosts: 3)), 'recommended_hosts_numbers<=3');
    });

    test('keeps the play times of the step chosen, one with no play time being in none', () {
      expect(expression(const CatalogueFilters(playTime: PlayTime.medium)), 'play_duration>=31 && play_duration<=60');
      expect(expression(const CatalogueFilters(playTime: PlayTime.long)), 'play_duration>=61');
      expect(expression(const CatalogueFilters(playTime: PlayTime.short)), 'play_duration>=1 && play_duration<=30');
    });

    test('keeps the activities inside, or outside, as chosen', () {
      expect(expression(const CatalogueFilters(placeKind: PlaceKind.indoor)), 'indoor=true');
      expect(expression(const CatalogueFilters(placeKind: PlaceKind.outdoor)), 'outdoor=true');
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
