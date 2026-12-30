import 'package:ajil/backend/backend.dart';
import 'package:ajil/core/data/mapper.dart';
import 'package:ajil/features/activities/models/activity.dart';
import 'package:ajil/features/activities/models/quick_mode.dart';
import 'package:ajil/features/activities/models/step.dart';
import 'package:ajil/features/activities/state/quick_mode.dart';
import 'package:ajil/features/user/models/user.dart';
import 'package:ajil/features/user/state/session.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/container.dart';
import '../../support/fake_crud.dart';

Payload game(String id, {int min = 0, int max = 0}) => {
  'id': id,
  'name': id,
  'participants_min': min,
  'participants_max': max,
};

/// Lets the reads behind the fake ports complete.
Future<void> settle() async {
  for (var i = 0; i < 5; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

/// Quick mode on [games], for a profile naming [participants] children, in the backend's order.
Future<ProviderContainer> quickMode(List<Payload> games, {int participants = 0}) async {
  final container = ProviderContainer(
    overrides: [
      crudFactoryProvider.overrideWithValue(
        FakeCrudFactory({
          'users': [
            {'id': 'u1', 'defaultParticipants': participants},
          ],
          'activities': games,
        }),
      ),
      authProviderProvider.overrideWithValue(FakeAuth(sessionRecord())),
      quickModeRandomProvider.overrideWithValue(null),
    ],
  );
  addTearDown(container.dispose);
  // As the router does: no private screen opens before the session is read.
  await container.read(sessionProvider.future);
  container.listen(quickModeProvider, (_, _) {});
  await settle();
  return container;
}

void main() {
  test('starts from the number of the profile, with a fallback when it names none', () {
    expect(quickModeParticipants(const FilterDefaults(participants: 24)), 24);
    expect(quickModeParticipants(const FilterDefaults()), quickModeFallbackParticipants);
  });

  test('passing past the last game starts over, and waits for a page not read yet', () {
    expect(indexAfterPass(0, loaded: 3, total: 3), 1);
    expect(indexAfterPass(2, loaded: 3, total: 3), 0);
    expect(indexAfterPass(2, loaded: 3, total: 5), isNull);
  });

  test("lists each material once, the stations' included", () {
    const activity = ActivityData(
      id: 'a',
      name: 'a',
      materials: [ActivityMaterial(id: '1', name: 'Foulards')],
      workshops: [
        ActivityWorkshop(
          id: 'w',
          name: 'w',
          materials: [
            ActivityMaterial(id: '2', name: 'Foulards'),
            ActivityMaterial(id: '3', name: 'Craies'),
          ],
        ),
      ],
    );

    expect(materialNamesOf(activity), ['Foulards', 'Craies']);
  });

  test('corrects the number and proposes only the games compatible with it', () async {
    final container = await quickMode([game('small', max: 8), game('big', min: 15)], participants: 6);
    expect(container.read(quickModeProvider).current!.id, 'small');

    container.read(quickModeProvider.notifier).setParticipants(20);
    await settle();

    final state = container.read(quickModeProvider);
    expect((state.participants, state.current!.id, state.canPass), (20, 'big', false));
  });

  test('passes through every compatible game, page after page, and goes back', () async {
    final games = [for (var i = 0; i < quickModePageSize + 3; i++) game('g$i')];
    final container = await quickMode(games);
    final notifier = container.read(quickModeProvider.notifier);

    final seen = <String>[container.read(quickModeProvider).current!.id];
    for (var i = 1; i < games.length; i++) {
      await notifier.pass();
      seen.add(container.read(quickModeProvider).current!.id);
    }
    expect(seen, [for (final each in games) each['id']]);

    notifier.back();
    expect(container.read(quickModeProvider).current!.id, seen[seen.length - 2]);
  });
}
