import 'package:ajil/backend/backend.dart';
import 'package:ajil/core/data/crud.dart';
import 'package:ajil/core/data/filters.dart';
import 'package:ajil/features/planning/api/preparation_item_mapper.dart';
import 'package:ajil/features/planning/models/preparation.dart';
import 'package:riverpod/riverpod.dart';

/// The checklists of a user's preparation blocks. The collection's rules keep each item to its
/// user, and a hook to the user's own blocks.
class PreparationItemsApi {
  const PreparationItemsApi(this._items);

  final DataCrud<PreparationItem> _items;

  /// More lines than one checklist or one month of activities holds.
  static const _limit = 500;

  /// The user's items on the checklist of [preparation].
  Future<List<PreparationItem>> of(String user, String preparation) async {
    final found = await _items.filter(
      FilterGroup([
        Filter('user', user, operator: FilterOperator.equals),
        Filter('preparation', preparation, operator: FilterOperator.equals),
      ]),
      const PageRequest(page: 1, perPage: _limit),
    );
    return found.items;
  }

  /// The user's items for any of [blocks], whichever preparation holds them. None for no blocks.
  Future<List<PreparationItem>> forBlocks(String user, Iterable<String> blocks) async {
    final wanted = blocks.toSet().toList();
    if (wanted.isEmpty) return const [];
    final found = await _items.filter(
      FilterGroup([
        Filter('user', user, operator: FilterOperator.equals),
        Filter('block', wanted, operator: FilterOperator.equals),
      ]),
      const PageRequest(page: 1, perPage: _limit),
    );
    return found.items;
  }

  Future<void> create(PreparationItem item) => _items.create(item);

  Future<void> setDone(String id, bool done) => _items.update(id, {'done': done});

  Future<void> remove(String id) => _items.remove(id);
}

final preparationItemsApiProvider = Provider(
  (ref) => PreparationItemsApi(
    ref.watch(crudFactoryProvider).of('planned_preparation_items', const PreparationItemMapper()),
  ),
);
