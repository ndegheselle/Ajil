import 'package:ajil/core/data/mapper.dart';
import 'package:ajil/core/files/file_url_resolver.dart';
import 'package:ajil/features/planning/models/preparation.dart';

/// A `planned_preparation_items` record: a line ticked on an activity block, as the activity said
/// it then. Nothing is expanded: the line is the item's own.
class PreparationItemMapper implements EntityMapper<PreparationItem> {
  const PreparationItemMapper();

  @override
  List<String> get relations => const [];

  @override
  PreparationItem toEntity(Payload payload, FileUrlResolver files) => PreparationItem(
    id: payload['id'] as String,
    user: payload['user'] as String,
    blockId: payload['block'] as String,
    kind: enumOf(LineKind.values, payload['kind']) ?? LineKind.material,
    label: payload['label'] as String? ?? '',
    quantity: payload['quantity'] as String? ?? '',
    workshop: payload['workshop'] as String? ?? '',
    materialId: payload['material'] as String? ?? '',
  );

  @override
  Payload toPayload(PreparationItem item) => {
    'user': item.user,
    'block': item.blockId,
    'kind': constantOf(item.kind),
    'material': item.materialId,
    'label': item.label,
    'quantity': item.quantity,
    'workshop': item.workshop,
  };
}
