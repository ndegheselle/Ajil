import 'package:ajil/core/data/mapper.dart';
import 'package:ajil/core/files/file_url_resolver.dart';
import 'package:ajil/features/follow_up/models/history.dart';

/// A `user_activity_history` record: who ran which activity, whether they finished it, the step
/// they left it at, and the planned block it was started from, if any. The activity is expanded
/// for its name only.
class HistoryMapper implements EntityMapper<HistoryEntry> {
  const HistoryMapper();

  @override
  List<String> get relations => const ['activity'];

  @override
  HistoryEntry toEntity(Payload payload, FileUrlResolver files) {
    final activity = (payload['expand'] as Map?)?['activity'] as Map?;
    // The backend dates every record it sends: one without a date was not saved yet.
    final created = payload['created'] as String?;

    return HistoryEntry(
      id: payload['id'] as String,
      user: payload['user'] as String,
      activityId: payload['activity'] as String,
      activityName: (activity?['name'] as String?) ?? '',
      state: enumOf(RunState.values, payload['state']) ?? RunState.started,
      step: (payload['step'] as num?)?.toInt() ?? 0,
      blockId: (payload['block'] as String?) ?? '',
      startedAt: created == null ? DateTime.now() : DateTime.parse(created).toLocal(),
    );
  }

  @override
  Payload toPayload(HistoryEntry entry) => {
    'user': entry.user,
    'activity': entry.activityId,
    'state': constantOf(entry.state),
    'step': entry.step,
    'block': entry.blockId,
  };
}
