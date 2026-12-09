import 'package:ajil/backend/backend.dart';
import 'package:ajil/core/data/crud.dart';
import 'package:ajil/core/data/filters.dart';
import 'package:ajil/features/planning/api/preparation_item_mapper.dart';
import 'package:ajil/features/planning/models/preparation.dart';
import 'package:riverpod/riverpod.dart';

/// The lines a user ticked on their activity blocks. The collection's rules keep each item to its
/// user, and a hook to the user's own activity blocks.
class PreparationItemsApi {
  const PreparationItemsApi(this._items);

  final DataCrud<PreparationItem> _items;

  /// More lines than the activities of one period hold.
  static const _limit = 500;

  /// The user's items ticked on any of [blocks]. None for no blocks.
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

  /// Ticks [line]: resolves to the item created.
  Future<PreparationItem> tick(PreparationItem line) => _items.create(line);

  /// Unticks the line the item [id] ticked.
  Future<void> untick(String id) => _items.remove(id);
}

final preparationItemsApiProvider = Provider(
  (ref) => PreparationItemsApi(
    ref.watch(crudFactoryProvider).of('planned_preparation_items', const PreparationItemMapper()),
  ),
);
