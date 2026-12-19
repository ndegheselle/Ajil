import 'package:ajil/core/data/mapper.dart';
import 'package:ajil/core/files/file_url_resolver.dart';
import 'package:ajil/features/activities/models/step.dart';

/// The app only reads these: a write would be the editor's (A04, A19), which is not built yet.
Never _readOnly(String what) => throw UnimplementedError('$what are written by the activity editor');

int _intOf(Object? value) => (value as num?)?.toInt() ?? 0;

/// The url a file column is served at, or empty when it holds none.
String urlOfColumn(Payload payload, String column, FileUrlResolver files) {
  final file = (payload[column] as String?) ?? '';
  return file.isEmpty ? '' : files.urlOf(payload, file);
}

/// An activity's link to a catalogue material, read with the material's name and management
/// mode folded in.
class ActivityMaterialMapper implements EntityMapper<ActivityMaterial> {
  const ActivityMaterialMapper();

  @override
  List<String> get relations => const ['material'];

  @override
  ActivityMaterial toEntity(Payload payload, FileUrlResolver files) {
    final material = (payload['expand'] as Map?)?['material'] as Map?;
    return ActivityMaterial(
      id: payload['id'] as String,
      name: (material?['name'] as String?) ?? '',
      quantity: (payload['quantity'] as String?) ?? '',
      materialId: (payload['material'] as String?) ?? '',
      management: enumOf(MaterialManagement.values, material?['management']),
    );
  }

  @override
  Payload toPayload(ActivityMaterial entity) => _readOnly('material links');
}

/// `file` is the stored file's name: the resource reads it as the url it is served at.
class StepResourceMapper implements EntityMapper<StepResource> {
  const StepResourceMapper();

  @override
  List<String> get relations => const [];

  @override
  StepResource toEntity(Payload payload, FileUrlResolver files) {
    return StepResource(
      id: payload['id'] as String,
      name: (payload['name'] as String?) ?? '',
      url: urlOfColumn(payload, 'file', files),
    );
  }

  @override
  Payload toPayload(StepResource entity) => _readOnly('resources');
}

class StepTipMapper implements EntityMapper<StepTip> {
  const StepTipMapper();

  @override
  List<String> get relations => const [];

  @override
  StepTip toEntity(Payload payload, FileUrlResolver files) => StepTip(
    id: payload['id'] as String,
    name: (payload['name'] as String?) ?? '',
    description: (payload['description'] as String?) ?? '',
  );

  @override
  Payload toPayload(StepTip entity) => _readOnly('tips');
}

/// The station a step names, read shallow: the activity expands the stations themselves.
class StepStationMapper implements EntityMapper<StepStation> {
  const StepStationMapper();

  @override
  List<String> get relations => const [];

  @override
  StepStation toEntity(Payload payload, FileUrlResolver files) =>
      StepStation(id: payload['id'] as String, name: (payload['name'] as String?) ?? '');

  @override
  Payload toPayload(StepStation entity) => _readOnly('stations');
}

/// A step's actions: `actions` is a JSON column, so it may hold anything, or nothing on a step
/// written before it existed. Only text is an action, trimmed, and a blank one is none.
List<String> _actionsOf(Object? value) => [
  if (value is List)
    for (final action in value)
      if (action is String && action.trim().isNotEmpty) action.trim(),
];

/// A step, with its relations read out of `expand`. `visual` is the stored picture's name, read
/// as the url it is served at. The columns the app sets aside — the visual brief and the end
/// criteria — are never read.
class StepMapper implements EntityMapper<ActivityStep> {
  const StepMapper();

  static const _materials = ActivityMaterialMapper();
  static const _resources = StepResourceMapper();
  static const _tips = StepTipMapper();
  static const _stations = StepStationMapper();

  @override
  List<String> get relations => [
    'materials',
    for (final relation in _materials.relations) 'materials.$relation',
    // Its files point at it.
    'activities_files_via_step',
    'tips',
    'workshops',
  ];

  @override
  ActivityStep toEntity(Payload payload, FileUrlResolver files) => ActivityStep(
    id: payload['id'] as String,
    kind: enumOf(StepKind.values, payload['kind']) ?? StepKind.custom,
    title: (payload['title'] as String?) ?? '',
    description: (payload['description'] as String?) ?? '',
    actions: _actionsOf(payload['actions']),
    duration: _intOf(payload['duration']),
    visualUrl: urlOfColumn(payload, 'visual', files),
    advice: (payload['advice'] as String?) ?? '',
    order: _intOf(payload['order']),
    materials: toEntities(payload, 'materials', _materials, files),
    resources: byName(toEntities(payload, 'activities_files_via_step', _resources, files), (file) => file.name),
    tips: toEntities(payload, 'tips', _tips, files),
    stations: toEntities(payload, 'workshops', _stations, files),
  );

  @override
  Payload toPayload(ActivityStep entity) => _readOnly('steps');
}
