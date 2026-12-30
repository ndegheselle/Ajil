/// The rules of Mode rapide (A06): the number it starts from, the order games are passed in and
/// what its card lists. Which games are compatible is the catalogue's participants filter.
library;

import 'package:ajil/features/activities/models/activity.dart';
import 'package:ajil/features/user/models/user.dart';

/// The number of players proposed when the profile names none.
const quickModeFallbackParticipants = 10;

int quickModeParticipants(FilterDefaults? defaults) => defaults?.participants ?? quickModeFallbackParticipants;

/// The index of the game after [index], with [loaded] games read out of [total]. Past the last
/// one it starts over, so passing always proposes a game. Null when the next one is not read yet.
int? indexAfterPass(int index, {required int loaded, required int total}) {
  if (index + 1 < loaded) return index + 1;
  return loaded < total ? null : 0;
}

/// What the game needs, its stations' material included, each name once.
List<String> materialNamesOf(ActivityData activity) {
  final materials = [...activity.materials, for (final workshop in activity.workshops) ...workshop.materials];
  return {for (final material in materials) material.name}.where((name) => name.isNotEmpty).toList();
}
