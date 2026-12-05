import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The actions ticked during a run of an activity in guided mode: by step id, the positions of
/// the step's actions. Kept while the app runs, so leaving the run and coming back keeps the
/// ticks, and dropped by *Terminer*; never written anywhere.
class RunChecklist extends Notifier<Map<String, Set<int>>> {
  RunChecklist(this.activityId);

  final String activityId;

  @override
  Map<String, Set<int>> build() => const {};

  void toggle(String stepId, int action) {
    final ticked = state[stepId] ?? const {};
    state = {
      ...state,
      stepId: ticked.contains(action)
          ? {
              for (final other in ticked)
                if (other != action) other,
            }
          : {...ticked, action},
    };
  }
}

final runChecklistProvider = NotifierProvider.family<RunChecklist, Map<String, Set<int>>, String>(RunChecklist.new);
