import 'package:ajil/features/activities/models/activity.dart';
import 'package:ajil/features/activities/models/favorites.dart';
import 'package:ajil/features/activities/models/feedback.dart';
import 'package:ajil/features/activities/models/run.dart';
import 'package:ajil/features/activities/models/step.dart';
import 'package:flutter_test/flutter_test.dart';

ActivityStep step(String id, StepKind kind, {int duration = 0, List<StepResource> resources = const []}) =>
    ActivityStep(id: id, kind: kind, duration: duration, resources: resources);

void main() {
  test('preparation is the steps preparing the game, play every other step, and no duration counts as 0', () {
    final timing = timingOf(
      ActivityData(
        id: 'a',
        name: 'A',
        steps: [
          step('1', StepKind.prepare, duration: 15),
          step('2', StepKind.custom, duration: 60),
          step('3', StepKind.conclusion),
        ],
      ),
    );

    expect((timing.preparation, timing.play, timing.total), (15, 60, 75));
  });

  test('a step has advice to show when it has tips, or advice of its own that is not blank', () {
    expect(hasAdvice(const ActivityStep(id: 's', kind: StepKind.custom, advice: '<p></p>')), isFalse);
    expect(hasAdvice(const ActivityStep(id: 's', kind: StepKind.custom, advice: '<p>Ralentir.</p>')), isTrue);
  });

  test('gathers the resources of every step, each once, in first-use order', () {
    const shared = StepResource(id: 'r1', name: 'Carte', url: '');
    const other = StepResource(id: 'r2', name: 'Indice', url: '');

    final resources = resourcesOf(
      ActivityData(
        id: 'a',
        name: 'A',
        steps: [
          step('1', StepKind.custom, resources: [shared]),
          step('2', StepKind.custom, resources: [other, shared]),
        ],
      ),
    );

    expect(resources.map((resource) => resource.id), ['r1', 'r2']);
  });

  test("a step's stations are the activity's own, whole and in the activity's order", () {
    const first = ActivityWorkshop(
      id: 'w1',
      name: 'Le laboratoire',
      materials: [ActivityMaterial(id: 'm', name: 'Loupe')],
    );
    const second = ActivityWorkshop(id: 'w2', name: 'La forge');
    const other = ActivityWorkshop(id: 'w3', name: 'Le port');
    const running = ActivityStep(
      id: 's',
      kind: StepKind.custom,
      stations: [
        StepStation(id: 'w2', name: 'La forge'),
        StepStation(id: 'w1', name: 'Le laboratoire'),
      ],
    );

    final stations = stationsOf(running, const ActivityData(id: 'a', name: 'A', workshops: [first, second, other]));

    expect(stations, [first, second]);
  });

  test("a resource's picture is its url when that is an image, query string or not", () {
    expect(pictureOf(const StepResource(id: 'r', name: '', url: 'f/a.JPG?thumb=1')), 'f/a.JPG?thumb=1');
    expect(pictureOf(const StepResource(id: 'r', name: '', url: 'f/a.pdf')), isEmpty);
  });

  group('where a run is', () {
    test('reads the 1-based step as an index', () => expect(runStepIndexOf('2', 5), 1));
    test('starts at the first step with no step or an unreadable one', () {
      expect(runStepIndexOf(null, 5), 0);
      expect(runStepIndexOf('deux', 5), 0);
    });
    test('goes to the nearest end past either end', () {
      expect(runStepIndexOf('9', 5), 4);
      expect(runStepIndexOf('0', 5), 0);
    });
  });

  test('an activity added twice is in the favorites once', () {
    const activity = ActivityData(id: 'a', name: 'A');
    expect(withFavorite(withFavorite(const [], activity), activity), hasLength(1));
  });

  group('the comment to save', () {
    test('is what was typed, trimmed', () => expect(commentToSave('', '  bien  '), 'bien'));
    test('is nothing when it is what is saved already', () => expect(commentToSave('bien', 'bien '), isNull));
    test('is empty when the field is emptied, taking the comment back', () => expect(commentToSave('bien', ''), ''));
  });

  group('pdfNameOf', () {
    String nameOf(String name) => pdfNameOf(ActivityData(id: 'a', name: name));

    test("keeps the activity's name, accents included", () {
      expect(nameOf('La quête du remède'), 'La quête du remède.pdf');
    });

    test('drops what a file system refuses', () {
      expect(nameOf('Jeu : « eau/feu » ?'), 'Jeu « eau feu ».pdf');
    });

    test('still names a file when nothing is left', () {
      expect(nameOf('???'), 'fiche.pdf');
    });
  });
}
