import 'package:ajil/backend/backend.dart';
import 'package:ajil/core/data/crud.dart';
import 'package:ajil/core/data/filters.dart';
import 'package:ajil/features/planning/api/event_mapper.dart';
import 'package:ajil/features/planning/api/scheduled_block_mapper.dart';
import 'package:ajil/features/planning/models/scheduled_block.dart';
import 'package:riverpod/riverpod.dart';

/// A user's blocks saved on the planning. The `planned_blocks` rules keep each to its user.
class ScheduledBlocksApi {
  const ScheduledBlocksApi(this._scheduled);

  final DataCrud<ScheduledBlock> _scheduled;

  /// As many as one screen lists.
  static const _limit = 200;

  /// The user's blocks taking part of [from, until), in the order they start.
  Future<List<ScheduledBlock>> between(String user, DateTime from, DateTime until) async {
    final found = await _scheduled.filter(
      FilterGroup([
        Filter('user', user, operator: FilterOperator.equals),
        Filter('start', backendDate(until), operator: FilterOperator.lessThan),
        Filter('end', backendDate(from), operator: FilterOperator.greaterThan),
      ]),
      const PageRequest(page: 1, perPage: _limit, sort: 'start'),
    );
    return found.items;
  }

  /// The user's blocks among [ids], in no particular order. None for no ids.
  Future<List<ScheduledBlock>> byIds(String user, Iterable<String> ids) async {
    final wanted = ids.toSet().toList();
    if (wanted.isEmpty) return const [];
    final found = await _scheduled.filter(
      FilterGroup([
        Filter('user', user, operator: FilterOperator.equals),
        Filter('id', wanted, operator: FilterOperator.equals),
      ]),
      PageRequest(page: 1, perPage: wanted.length),
    );
    return found.items;
  }

  /// Resolves to the block as saved, with its id.
  Future<ScheduledBlock> create(ScheduledBlock block) => _scheduled.create(block);

  /// Writes [block]'s kind, activity, label and times over the record it was read from. Its user is
  /// left as it is: the rules refuse a block changing hands.
  Future<void> update(ScheduledBlock block) {
    final changes = const ScheduledBlockMapper().toPayload(block)..remove('user');
    return _scheduled.update(block.id, changes);
  }

  Future<void> remove(String id) => _scheduled.remove(id);
}

final scheduledBlocksApiProvider = Provider(
  (ref) => ScheduledBlocksApi(ref.watch(crudFactoryProvider).of('planned_blocks', const ScheduledBlockMapper())),
);
