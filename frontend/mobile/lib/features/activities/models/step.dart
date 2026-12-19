/// One step of an activity, and what hangs off it: the materials it recalls, its resources, its
/// tips and the stations it runs.
library;

import 'package:ajil/core/data/mapper.dart';

enum StepKind {
  /// Preparing the game, before the children arrive.
  prepare,

  /// A step the author wrote freely.
  custom,
  conclusion,
}

/// What becomes of a material once the activity is over, whatever its category.
enum MaterialManagement {
  /// Used up.
  consumable,

  /// Kept for the next time.
  reusable,

  /// Gathered for recycling.
  recoverable,

  /// Borrowed, and given back.
  borrowed,
}

/// Something the activity needs, with how much of it: the activity's link to a catalogue
/// material. [name] is the catalogue material's, carried along so a list of them reads as one.
class ActivityMaterial implements Identified {
  const ActivityMaterial({
    required this.id,
    required this.name,
    this.quantity = '',
    this.materialId = '',
    this.management,
  });

  /// The link's own id: a new one each time the activity is imported again.
  @override
  final String id;
  final String name;

  /// The catalogue material it names, whose id survives an import. Empty when unknown.
  final String materialId;

  /// Free text: "one per team" is a quantity too.
  final String quantity;

  /// The catalogue material's, carried along as [name] is. Null when it has none.
  final MaterialManagement? management;
}

/// A file uploaded for one step, or for the activity itself: its documents to print.
class StepResource implements Identified {
  const StepResource({required this.id, required this.name, required this.url});

  @override
  final String id;
  final String name;

  /// Where the stored file can be read.
  final String url;
}

/// A piece of advice for running a step, from the catalogue every step draws from.
class StepTip implements Identified {
  const StepTip({required this.id, required this.name, required this.description});

  @override
  final String id;
  final String name;

  /// Rich text.
  final String description;
}

/// A station the step runs, by name only: the activity holds the station itself, materials
/// included, and `stationsOf` finds it there.
class StepStation implements Identified {
  const StepStation({required this.id, required this.name});

  @override
  final String id;
  final String name;
}

class ActivityStep implements Identified {
  const ActivityStep({
    required this.id,
    required this.kind,
    this.title = '',
    this.description = '',
    this.actions = const [],
    this.duration = 0,
    this.visualUrl = '',
    this.advice = '',
    this.order = 0,
    this.materials = const [],
    this.resources = const [],
    this.tips = const [],
    this.stations = const [],
  });

  @override
  final String id;
  final StepKind kind;
  final String title;

  /// Rich text.
  final String description;

  /// What the leader does in the step, in order: plain text, one action each. The guided mode
  /// lists them to tick.
  final List<String> actions;

  /// Estimated, in minutes. 0 when the author gave none.
  final int duration;

  /// Where the step's picture can be read. Empty when it has none.
  final String visualUrl;

  /// Rich text: advice written for this activity, where [tips] are the catalogue's.
  final String advice;

  /// Its place in the activity, from 0.
  final int order;

  /// The activity's own, recalled here.
  final List<ActivityMaterial> materials;
  final List<StepResource> resources;
  final List<StepTip> tips;
  final List<StepStation> stations;
}

/// The steps in the order the activity runs them; two of the same order keep the order they came in.
List<ActivityStep> inStepOrder(List<ActivityStep> steps) {
  // `List.sort` is not stable: the place each came in settles a tie.
  final placed = steps.indexed.toList()
    ..sort((a, b) {
      final byOrder = a.$2.order.compareTo(b.$2.order);
      return byOrder != 0 ? byOrder : a.$1.compareTo(b.$1);
    });
  return [for (final (_, step) in placed) step];
}

/// A list of records the activity holds, by name: materials, stations and files have no order of
/// their own, only steps do.
List<T> byName<T>(List<T> items, String Function(T item) nameOf) =>
    [...items]..sort((a, b) => nameOf(a).toLowerCase().compareTo(nameOf(b).toLowerCase()));

/// Whether a step has advice to show: the catalogue's tips, or its own.
bool hasAdvice(ActivityStep step) => step.tips.isNotEmpty || !isBlankHtml(step.advice);

/// Whether rich text holds no text: an editor emptied by hand leaves `<p></p>` behind.
bool isBlankHtml(String html) => html.replaceAll(RegExp(r'<[^>]*>'), '').replaceAll('&nbsp;', ' ').trim().isEmpty;

/// What a resource shows as its picture: its own url when it is an image, empty otherwise (a
/// PDF).
String pictureOf(StepResource resource) =>
    RegExp(r'\.(png|jpe?g|gif|webp)(\?|$)', caseSensitive: false).hasMatch(resource.url) ? resource.url : '';
