/// What the user ran: one entry per run of an activity in the guided mode.
library;

import 'package:ajil/core/data/mapper.dart';

/// A run is started when the guided mode opens, and finished by its *Terminer*. One left halfway
/// stays started.
enum RunState { started, finished }

class HistoryEntry implements Identified {
  const HistoryEntry({
    required this.id,
    required this.user,
    required this.activityId,
    required this.state,
    required this.startedAt,
    this.activityName = '',
    this.step = 0,
    this.blockId = '',
  });

  /// Empty until the backend created it.
  @override
  final String id;
  final String user;
  final String activityId;

  /// Empty when the activity can no longer be read: a draft, for anyone but an admin.
  final String activityName;
  final RunState state;

  /// Where the run was left, 1-based, as the user counts; 0 when no step was recorded.
  final int step;

  /// The planned block it was started from; empty for a run started from the sheet, and once the
  /// block is gone or runs another activity.
  final String blockId;

  /// In the device's time.
  final DateTime startedAt;
}
