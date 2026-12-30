import 'package:ajil/app/app.dart';
import 'package:ajil/backend/backend.dart';
import 'package:ajil/core/data/mapper.dart';
import 'package:ajil/features/planning/api/event_mapper.dart';
import 'package:ajil/features/planning/models/event.dart';
import 'package:ajil/features/planning/state/planning.dart';
import 'package:ajil/features/user/api/preferences_api.dart';
import 'package:ajil/ui/i18n/strings.g.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:kalender/kalender.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/container.dart';
import 'support/fake_crud.dart';

/// The day the planning specs take for today: a Wednesday, so that tomorrow is in the same week,
/// and a block on it is in a column on screen without scrolling the week.
final _wednesday = DateTime(2026, 12, 9);

/// The app mounted whole on the fake ports, in French: the router, the shell, the theme and the
/// screens as a user would meet them.
Future<void> pumpApp(
  WidgetTester tester, {
  Payload? user,
  Map<String, List<Payload>> seeds = const {},
  DateTime? today,
  FakeCrudFactory? crud,
}) async {
  SharedPreferences.setMockInitialValues({});
  await initializeDateFormatting();
  final preferences = await SharedPreferences.getInstance();
  LocaleSettings.setLocale(AppLocale.fr);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        crudFactoryProvider.overrideWithValue(crud ?? FakeCrudFactory(seeds)),
        authProviderProvider.overrideWithValue(FakeAuth(user)),
        sharedPreferencesProvider.overrideWithValue(preferences),
        if (today != null) todayProvider.overrideWithValue(dayOf(today)),
      ],
      child: TranslationProvider(child: const AjilApp()),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('nobody signed in lands on the login', (tester) async {
    await pumpApp(tester);

    expect(find.text('Recevoir un code par e-mail'), findsOneWidget);
    expect(find.text('Catalogue'), findsNothing);
  });

  testWidgets('a user who never saw the onboarding is shown it first', (tester) async {
    await pumpApp(
      tester,
      user: sessionRecord(onboarded: false),
      seeds: {
        'users': [
          {'id': 'u1'},
        ],
      },
    );

    expect(find.text('Bienvenue !'), findsOneWidget);
  });

  testWidgets('a signed-in user lands on the catalogue, with the dock, and opens an activity', (tester) async {
    await pumpApp(
      tester,
      user: sessionRecord(),
      seeds: {
        'users': [
          {'id': 'u1', 'favorites': <String>[]},
        ],
        'activities': [
          {'id': 'a1', 'name': 'La quête du remède', 'format': 'BIG_GAME', 'state': 'PUBLISHED'},
        ],
      },
    );

    expect(find.text('Pédagogie'), findsOneWidget, reason: 'the dock');
    expect(find.text('La quête du remède'), findsOneWidget);

    await tester.tap(find.text('La quête du remède'));
    await tester.pumpAndSettle();

    // "Mode guidé" is only the play button's tooltip, not on screen until it is pressed long.
    expect(find.byIcon(FLucideIcons.play), findsOneWidget, reason: 'the sheet, with its guided mode button');
    expect(find.text('Pédagogie'), findsNothing, reason: 'a sheet is full screen, over the dock');
  });

  testWidgets('an activity unpublished since is gone from the favorites once they are back on screen', (tester) async {
    const activity = {'id': 'a1', 'name': 'La quête du remède', 'state': 'PUBLISHED'};
    final crud = FakeCrudFactory({
      'users': [
        {
          'id': 'u1',
          'favorites': ['a1'],
          'expand': {
            'favorites': [activity],
          },
        },
      ],
      'activities': [activity],
    });
    await pumpApp(tester, user: sessionRecord(), crud: crud);

    await tester.tap(find.text('Favoris'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('La quête du remède').hitTestable());
    await tester.pumpAndSettle();

    // What the backend answers a user once the activity is a draft again.
    crud.records['users']!.single.remove('expand');
    crud.records['activities']!.clear();
    await tester.tap(find.byIcon(FLucideIcons.chevronLeft));
    await tester.pumpAndSettle();

    expect(find.text('La quête du remède'), findsNothing);
  });

  testWidgets('a number of children typed in its quick filter is applied, and reads on its pill', (tester) async {
    await pumpApp(
      tester,
      user: sessionRecord(),
      seeds: {
        'users': [
          {'id': 'u1', 'favorites': <String>[]},
        ],
      },
    );

    await tester.tap(find.text('Enfants'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText).last, '012');
    await tester.pump();
    await tester.tap(find.text('Appliquer'));
    await tester.pumpAndSettle();

    expect(find.text('12 enfants'), findsOneWidget);
  });

  testWidgets("a sheet opens its preparation, which lists its material to read, and goes back to it", (tester) async {
    await pumpApp(
      tester,
      user: sessionRecord(),
      seeds: {
        'users': [
          {'id': 'u1', 'favorites': <String>[]},
        ],
        'activities': [
          {
            'id': 'a1',
            'name': 'La quête du remède',
            'state': 'PUBLISHED',
            'expand': {
              'activities_materials_via_activity': [
                {
                  'id': 'm1',
                  'quantity': 'Un par équipe',
                  'expand': {
                    'material': {'id': 'c1', 'name': 'Foulards'},
                  },
                },
              ],
            },
          },
        ],
      },
    );

    await tester.tap(find.text('La quête du remède'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Préparation et matériel'));
    await tester.pumpAndSettle();

    expect(find.text('Préparation'), findsOneWidget);
    expect(find.text('Un par équipe'), findsOneWidget);

    expect(find.text('Foulards'), findsOneWidget);
    expect(find.byType(FCheckbox), findsNothing, reason: 'it is ticked off on the activity planned');

    await tester.tap(find.text('Retour à la fiche'));
    await tester.pumpAndSettle();
    expect(find.text('Préparation et matériel'), findsOneWidget, reason: 'back on the sheet');
  });

  testWidgets(
    "the guided mode lists a step's actions to tick, keeps the ticks across steps, and drops them on finishing",
    (tester) async {
      await pumpApp(
        tester,
        user: sessionRecord(),
        seeds: {
          'users': [
            {'id': 'u1', 'favorites': <String>[]},
          ],
          'activities': [
            {
              'id': 'a1',
              'name': 'La quête du remède',
              'state': 'PUBLISHED',
              'expand': {
                'activities_steps_via_activity': [
                  {
                    'id': 's1',
                    'kind': 'PREPARE',
                    'title': 'Cacher les indices',
                    'actions': ['Cacher le coffre', 'Installer les ateliers'],
                  },
                  {'id': 's2', 'kind': 'CONCLUSION', 'title': 'Le partage du butin'},
                ],
              },
            },
          ],
        },
      );

      await tester.tap(find.text('La quête du remède'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(FLucideIcons.play));
      await tester.pumpAndSettle();

      bool ticked(int action) => tester.widgetList<FCheckbox>(find.byType(FCheckbox)).elementAt(action).value;

      expect(find.text('Actions'), findsOneWidget);
      await tester.tap(find.text('Installer les ateliers'));
      await tester.pumpAndSettle();
      expect([ticked(0), ticked(1)], [false, true]);

      await tester.tap(find.text('Suivant'));
      await tester.pumpAndSettle();
      expect(find.byType(FCheckbox), findsNothing, reason: 'a step without actions lists none');

      await tester.tap(find.text('Précédent'));
      await tester.pumpAndSettle();
      expect([ticked(0), ticked(1)], [false, true], reason: 'the ticks outlive the step');

      await tester.tap(find.text('Suivant'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Terminer'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Quitter'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(FLucideIcons.play));
      await tester.pumpAndSettle();
      expect([ticked(0), ticked(1)], [false, false], reason: 'a new run starts with nothing ticked');
    },
  );

  testWidgets("the Planning tab opens on the week, today's events heading their day, and lists them on demand", (
    tester,
  ) async {
    final today = _wednesday;
    await pumpApp(
      tester,
      today: today,
      user: sessionRecord(),
      seeds: {
        'users': [
          {'id': 'u1', 'favorites': <String>[]},
        ],
        'events': [
          {
            'id': 'e1',
            'owner': 'u1',
            'name': 'Sortie SG',
            'start': backendDate(DateTime(today.year, today.month, today.day, 9, 30)),
            'end': backendDate(DateTime(today.year, today.month, today.day, 17, 30)),
            'status': 'PREPARING',
          },
        ],
      },
    );

    await tester.tap(find.text('Planning').last);
    await tester.pumpAndSettle();
    expect(find.text('Sortie SG'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Affichage'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Jour'));
    await tester.pumpAndSettle();
    expect(find.text('Sortie SG'), findsOneWidget, reason: 'today alone');
    await tester.fling(find.byType(KalenderView), const Offset(-400, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Sortie SG'), findsNothing, reason: 'swiped to tomorrow');
    await tester.fling(find.byType(KalenderView), const Offset(400, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Sortie SG'), findsOneWidget, reason: 'back to today');

    await tester.tap(find.bySemanticsLabel('Affichage'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mois'));
    await tester.pumpAndSettle();
    expect(find.text('Sortie SG'), findsOneWidget, reason: 'in its day of the month');

    await tester.tap(find.bySemanticsLabel('Affichage'));
    await tester.pumpAndSettle();
    // The menu's, not the dock's.
    await tester.tap(find.descendant(of: find.byType(FItem), matching: find.text('Planning')));
    await tester.pumpAndSettle();
    expect(find.text('9h30–17h30 · Préparation en cours'), findsOneWidget, reason: 'the schedule says when');
  });

  testWidgets('an activity block picks its activity in the catalogue, back on its page, and is saved there', (
    tester,
  ) async {
    await pumpApp(
      tester,
      user: sessionRecord(),
      seeds: {
        'users': [
          {'id': 'u1', 'favorites': <String>[]},
        ],
        'activities': [
          {'id': 'a1', 'name': 'La quête du remède', 'format': 'BIG_GAME', 'state': 'PUBLISHED'},
        ],
      },
    );

    await tester.tap(find.text('Planning').last);
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Ajouter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Une activité'));
    await tester.pumpAndSettle();
    expect(find.text('Nouvelle activité'), findsOneWidget, reason: "the block's page");
    final save = find.bySemanticsLabel('Enregistrer');
    expect(tester.widget<FButton>(find.ancestor(of: save, matching: find.byType(FButton))).onPress, isNull);

    await tester.tap(find.text('Choisir une activité'));
    await tester.pumpAndSettle();
    expect(find.text('Choisissez une activité'), findsOneWidget, reason: 'the catalogue, picking');
    await tester.tap(find.text('La quête du remède'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Choisir cette activité'));
    await tester.pumpAndSettle();

    expect(find.text('Nouvelle activité'), findsOneWidget, reason: "back on the block's page");
    expect(find.text('La quête du remède'), findsOneWidget, reason: 'the activity picked');
    expect(find.text('Changer d\'activité'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Enregistrer'));
    await tester.pumpAndSettle();

    expect(find.text('Nouvelle activité'), findsNothing, reason: 'back on the planning');
    expect(find.text('Choisissez une activité'), findsNothing, reason: 'picking done');
    expect(find.text('La quête du remède'), findsOneWidget, reason: 'the block, at 9h on the day chosen');
  });

  testWidgets('a time the user names is saved once it has a name', (tester) async {
    await pumpApp(
      tester,
      user: sessionRecord(),
      seeds: {
        'users': [
          {'id': 'u1', 'favorites': <String>[]},
        ],
      },
    );
    await tester.tap(find.text('Planning').last);
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Ajouter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Un temps'));
    await tester.pumpAndSettle();

    // In the page's header.
    final save = find.bySemanticsLabel('Enregistrer');
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.text('Nouveau bloc'), findsOneWidget, reason: 'no name yet: nothing is saved');

    await tester.enterText(find.byType(EditableText).first, 'Repas');
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(find.text('Nouveau bloc'), findsNothing, reason: 'the page closed');
    expect(find.text('Repas'), findsOneWidget);
  });

  testWidgets('a planned activity is prepared on its block, which then shows it ready', (tester) async {
    final tomorrow = DateTime(_wednesday.year, _wednesday.month, _wednesday.day + 1, 10);
    await pumpApp(
      tester,
      today: _wednesday,
      user: sessionRecord(),
      seeds: {
        'users': [
          {'id': 'u1', 'favorites': <String>[]},
        ],
        'activities': [
          {
            'id': 'a1',
            'name': 'La quête du remède',
            'state': 'PUBLISHED',
            'expand': {
              'activities_materials_via_activity': [
                {
                  'id': 'm1',
                  'material': 'c1',
                  'quantity': '4',
                  'expand': {
                    'material': {'id': 'c1', 'name': 'Foulards'},
                  },
                },
              ],
              'activities_workshops_via_activity': [
                {
                  'id': 'w1',
                  'name': 'Le laboratoire',
                  'expand': {
                    'materials': [
                      {
                        'id': 'm2',
                        'material': 'c2',
                        'quantity': '20',
                        'expand': {
                          'material': {'id': 'c2', 'name': 'Cartes indices'},
                        },
                      },
                    ],
                  },
                },
              ],
              'activities_steps_via_activity': [
                {'id': 's1', 'kind': 'PREPARE', 'title': 'Cacher les indices'},
                {'id': 's2', 'kind': 'CONCLUSION', 'title': 'Le partage du butin'},
              ],
            },
          },
        ],
        'planned_blocks': [
          {
            'id': 'b1',
            'user': 'u1',
            'kind': 'ACTIVITY',
            'activity': 'a1',
            'label': 'La quête du remède',
            'start': backendDate(tomorrow),
            'end': backendDate(tomorrow.add(const Duration(hours: 1))),
          },
        ],
      },
    );
    await tester.tap(find.text('Planning').last);
    await tester.pumpAndSettle();
    expect(find.byIcon(FLucideIcons.clipboardList), findsOneWidget, reason: 'not prepared yet');

    final chip = find.text('La quête du remède').first;
    await tester.ensureVisible(chip);
    await tester.pumpAndSettle();
    await tester.tap(chip);
    await tester.pumpAndSettle();

    expect(find.text('À préparer'), findsOneWidget);
    expect(find.text('0 / 3'), findsOneWidget);
    expect(find.text('Station · Le laboratoire'), findsOneWidget);
    for (final line in ['Foulards', 'Cartes indices', 'Cacher les indices']) {
      await tester.ensureVisible(find.text(line));
      await tester.pumpAndSettle();
      await tester.tap(find.text(line));
      await tester.pumpAndSettle();
    }
    expect(find.text('Prête'), findsOneWidget, reason: 'every line ticked, and saved');

    await tester.tap(find.bySemanticsLabel('Fermer'));
    await tester.pumpAndSettle();
    expect(find.byIcon(FLucideIcons.clipboardCheck), findsOneWidget, reason: 'the planning shows it ready');
    expect(find.byIcon(FLucideIcons.clipboardList), findsNothing);
  });

  testWidgets('a planned activity starts in the guided mode from its block, which shows it started', (tester) async {
    final today = DateTime(_wednesday.year, _wednesday.month, _wednesday.day, 10);
    await pumpApp(
      tester,
      today: _wednesday,
      user: sessionRecord(),
      seeds: {
        'users': [
          {'id': 'u1', 'favorites': <String>[]},
        ],
        'activities': [
          {
            'id': 'a1',
            'name': 'La quête du remède',
            'state': 'PUBLISHED',
            'expand': {
              'activities_steps_via_activity': [
                {'id': 's1', 'kind': 'PREPARE', 'title': 'Cacher les indices'},
                {'id': 's2', 'kind': 'CONCLUSION', 'title': 'Le partage du butin'},
              ],
            },
          },
        ],
        'planned_blocks': [
          {
            'id': 'b1',
            'user': 'u1',
            'kind': 'ACTIVITY',
            'activity': 'a1',
            'label': 'La quête du remède',
            'start': backendDate(today),
            'end': backendDate(today.add(const Duration(hours: 1))),
          },
        ],
      },
    );
    await tester.tap(find.text('Planning').last);
    await tester.pumpAndSettle();

    Future<void> openBlock() async {
      final chip = find.text('La quête du remède').first;
      await tester.ensureVisible(chip);
      await tester.pumpAndSettle();
      await tester.tap(chip);
      await tester.pumpAndSettle();
    }

    await openBlock();
    await tester.tap(find.text('Lancer'));
    await tester.pumpAndSettle();
    expect(find.text('Cacher les indices'), findsOneWidget, reason: 'the guided mode, at its first step');
    await tester.tap(find.text('Suivant'));
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text("Reprendre à l'étape 2"), findsOneWidget, reason: "back on the block's page");
    await tester.tap(find.bySemanticsLabel('Fermer'));
    await tester.pumpAndSettle();
    expect(find.byIcon(FLucideIcons.circlePlay), findsOneWidget, reason: 'its chip shows it started');
    await openBlock();
    expect(find.text("Reprendre à l'étape 2"), findsOneWidget);
  });

  testWidgets('quick mode covers the tabs, swipes between games, runs one and comes back where it was', (tester) async {
    Payload game(String id, String name, {int min = 0}) => {
      'id': id,
      'name': name,
      'participants_min': min,
      'participants_max': 0,
      'expand': {
        'activities_steps_via_activity': [
          {'id': 's-$id', 'kind': 'CONCLUSION', 'title': 'Le partage du butin', 'duration': 20},
        ],
      },
    };
    await pumpApp(
      tester,
      user: sessionRecord(),
      seeds: {
        'users': [
          {'id': 'u1', 'favorites': <String>[], 'defaultParticipants': 12},
        ],
        'activities': [
          game('a1', 'La quête du remède'),
          game('a2', 'Le béret'),
          game('a3', 'La grande armée', min: 30),
        ],
      },
    );
    await tester.tap(find.text('Planning').last);
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Mode rapide'));
    await tester.pumpAndSettle();
    expect(find.text('Pédagogie'), findsNothing, reason: 'no dock');
    expect(find.widgetWithText(FTextField, '12'), findsOneWidget, reason: "the profile's number");

    String shown() => [
      'La quête du remède',
      'Le béret',
      'La grande armée',
    ].where((name) => find.text(name).hitTestable().evaluate().isNotEmpty).single;

    final first = shown();
    await tester.fling(find.text(first), const Offset(-300, 0), 1000);
    await tester.pumpAndSettle();
    final second = shown();
    expect(second, isNot(first), reason: 'swiped to the next game');
    await tester.fling(find.text(second), const Offset(300, 0), 1000);
    await tester.pumpAndSettle();
    expect(shown(), first, reason: 'swiped back');
    await tester.tap(find.text('Passer'));
    await tester.pumpAndSettle();
    expect(shown(), second);
    await tester.tap(find.text('Passer'));
    await tester.pumpAndSettle();
    expect(shown(), first, reason: 'the game for 30 is never proposed, and passing starts over');

    await tester.tap(find.text('Lancer'));
    await tester.pumpAndSettle();
    expect(find.text('Le partage du butin'), findsOneWidget, reason: 'the guided mode');
    await tester.tap(find.byIcon(FLucideIcons.chevronLeft).hitTestable());
    await tester.pumpAndSettle();
    expect(find.text('Passer'), findsOneWidget, reason: 'back on quick mode');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Pédagogie'), findsOneWidget, reason: 'back with the dock');
    expect(find.text('Passer'), findsNothing);
    expect(find.byType(KalenderView), findsOneWidget, reason: 'on the Planning it was opened from');
  });

  testWidgets('quick mode says when no game suits the number, and opens the catalogue only when asked', (tester) async {
    await pumpApp(
      tester,
      user: sessionRecord(),
      seeds: {
        'users': [
          {'id': 'u1', 'favorites': <String>[]},
        ],
        'activities': [
          {'id': 'a1', 'name': 'Le béret', 'participants_min': 0, 'participants_max': 8},
        ],
      },
    );
    await tester.tap(find.bySemanticsLabel('Mode rapide'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Aucun jeu ne convient'), findsOneWidget);

    await tester.enterText(find.byType(EditableText), '8');
    await tester.pumpAndSettle();
    expect(find.text('Le béret'), findsOneWidget);
    expect(find.text('Sans matériel'), findsOneWidget);
    expect(tester.widget<FButton>(find.widgetWithText(FButton, 'Passer')).onPress, isNull, reason: 'the only one');

    await tester.tap(find.bySemanticsLabel('Explorer le catalogue'));
    await tester.pumpAndSettle();
    expect(find.text('Pédagogie'), findsOneWidget);
    expect(find.text('Passer'), findsNothing);
  });

  testWidgets('a dock tab that is not built yet says so', (tester) async {
    await pumpApp(
      tester,
      user: sessionRecord(),
      seeds: {
        'users': [
          {'id': 'u1', 'favorites': <String>[]},
        ],
      },
    );

    await tester.tap(find.text('Pédagogie'));
    await tester.pumpAndSettle();

    expect(find.text('Bientôt disponible'), findsOneWidget);
    expect(find.text('MAQUETTE D01'), findsOneWidget);
  });

  testWidgets('the Suivi tab lists the runs under Historique', (tester) async {
    await pumpApp(
      tester,
      user: sessionRecord(),
      seeds: {
        'users': [
          {'id': 'u1', 'favorites': <String>[]},
        ],
        'user_activity_history': [
          {
            'id': 'h1',
            'user': 'u1',
            'activity': 'a1',
            'state': 'FINISHED',
            'created': '2026-12-01 09:00:00.000Z',
            'expand': {
              'activity': {'id': 'a1', 'name': 'Chasse au trésor'},
            },
          },
        ],
      },
    );

    await tester.tap(find.text('Suivi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Historique'));
    await tester.pumpAndSettle();

    expect(find.text('Chasse au trésor'), findsOneWidget);
  });

  testWidgets('a run left halfway shows the step it resumes at', (tester) async {
    await pumpApp(
      tester,
      user: sessionRecord(),
      seeds: {
        'users': [
          {'id': 'u1', 'favorites': <String>[]},
        ],
        'user_activity_history': [
          {
            'id': 'h1',
            'user': 'u1',
            'activity': 'a1',
            'state': 'STARTED',
            'step': 3,
            'created': '2026-12-01 09:00:00.000Z',
            'expand': {
              'activity': {'id': 'a1', 'name': 'Chasse au trésor'},
            },
          },
        ],
      },
    );

    await tester.tap(find.text('Suivi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Historique'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Étape 3 · '), findsOneWidget);
  });

  group('on a wide screen', () {
    const catalogue = {
      'users': [
        {'id': 'u1', 'favorites': <String>[]},
      ],
      'activities': [
        {'id': 'a1', 'name': 'La quête du remède', 'format': 'BIG_GAME', 'state': 'PUBLISHED'},
      ],
    };

    /// A laptop's screen: past the width where the tabs leave the dock for a sidebar.
    void widen(WidgetTester tester) {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }

    Finder inSidebar(String text) => find.descendant(of: find.byType(FSidebar), matching: find.text(text));

    bool selected(WidgetTester tester, String tab) =>
        tester.widget<FSidebarItem>(find.ancestor(of: inSidebar(tab), matching: find.byType(FSidebarItem))).selected;

    testWidgets('the tabs are a sidebar, and an activity opens beside it', (tester) async {
      widen(tester);
      await pumpApp(tester, user: sessionRecord(), seeds: catalogue);

      expect(find.byType(FBottomNavigationBar), findsNothing, reason: 'no dock');
      expect(selected(tester, 'Catalogue'), isTrue);

      await tester.tap(find.text('La quête du remède'));
      await tester.pumpAndSettle();
      expect(find.byIcon(FLucideIcons.play), findsOneWidget, reason: 'the sheet');
      expect(inSidebar('Pédagogie'), findsOneWidget, reason: 'beside the sidebar, not over it');
      expect(selected(tester, 'Catalogue'), isTrue, reason: 'the tab the sheet was opened from');

      await tester.tap(inSidebar('Planning'));
      await tester.pumpAndSettle();
      expect(find.byIcon(FLucideIcons.play), findsNothing, reason: 'the sheet closed for the tab');
      expect(selected(tester, 'Planning'), isTrue);
    });

    testWidgets('quick mode drops the sidebar, which comes back on leaving it', (tester) async {
      widen(tester);
      await pumpApp(tester, user: sessionRecord(), seeds: catalogue);

      await tester.tap(find.bySemanticsLabel('Mode rapide'));
      await tester.pumpAndSettle();
      expect(find.byType(FSidebar), findsNothing);

      await tester.tap(find.byIcon(FLucideIcons.chevronLeft));
      await tester.pumpAndSettle();
      expect(find.byType(FSidebar), findsOneWidget);
    });

    testWidgets('a view stays open as the window is widened past the breakpoint, and narrowed back', (tester) async {
      await pumpApp(tester, user: sessionRecord(), seeds: catalogue);
      await tester.tap(find.text('La quête du remède'));
      await tester.pumpAndSettle();

      widen(tester);
      await tester.pumpAndSettle();
      expect(find.byType(FSidebar), findsOneWidget);
      expect(find.byIcon(FLucideIcons.play), findsOneWidget, reason: 'still on the sheet');

      tester.view.reset();
      await tester.pumpAndSettle();
      expect(find.byType(FSidebar), findsNothing);
      expect(find.byIcon(FLucideIcons.play), findsOneWidget, reason: 'still on the sheet');
    });

    testWidgets('a short choice opens in a dialog rather than from the bottom', (tester) async {
      widen(tester);
      await pumpApp(tester, user: sessionRecord(), seeds: catalogue);

      await tester.tap(find.bySemanticsLabel('Filtrer les activités'));
      await tester.pumpAndSettle();

      expect(find.byType(FDialog), findsOneWidget);
      expect(find.text('Filtres'), findsOneWidget);
    });
  });
}
