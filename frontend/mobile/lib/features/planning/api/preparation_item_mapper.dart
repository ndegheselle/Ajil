import 'package:ajil/core/data/mapper.dart';
import 'package:ajil/core/files/file_url_resolver.dart';
import 'package:ajil/features/planning/models/preparation.dart';

/// A `planned_preparation_items` record: the preparation block whose checklist it is on, the
/// activity block it is for, and the line copied from the activity. Nothing is expanded: the line
/// is the item's own.
class PreparationItemMapper implements EntityMapper<PreparationItem> {
  const PreparationItemMapper();

  @override
  List<String> get relations => const [];

  @override
  PreparationItem toEntity(Payload payload, FileUrlResolver files) => PreparationItem(
    id: payload['id'] as String,
    user: payload['user'] as String,
    preparationId: payload['preparation'] as String,
    blockId: payload['block'] as String,
    label: payload['label'] as String? ?? '',
    quantity: payload['quantity'] as String? ?? '',
    workshop: payload['workshop'] as String? ?? '',
    materialId: payload['material'] as String? ?? '',
    done: payload['done'] as bool? ?? false,
  );

  @override
  Payload toPayload(PreparationItem item) => {
    'user': item.user,
    'preparation': item.preparationId,
    'block': item.blockId,
    'material': item.materialId,
    'label': item.label,
    'quantity': item.quantity,
    'workshop': item.workshop,
    'done': item.done,
  };
}
