import 'package:ajil/core/data/filters.dart';
import 'package:ajil/core/data/mapper.dart';
import 'package:ajil/core/files/file_url_resolver.dart';
import 'package:ajil/features/activities/api/step_mapper.dart';
import 'package:ajil/features/activities/models/activity.dart';
import 'package:ajil/features/activities/models/catalogue_filters.dart';
import 'package:ajil/features/activities/models/step.dart';

int _intOf(Object? value) => (value as num?)?.toInt() ?? 0;

/// PocketBase stores an empty number as 0, and no bound means anything by a 0: 0 is unset.
int? rangeEndOf(Object? value) {
  final bound = _intOf(value);
  return bound == 0 ? null : bound;
}

class ActivityTagMapper implements EntityMapper<ActivityTag> {
  const ActivityTagMapper();

  @override
  List<String> get relations => const [];

  @override
  ActivityTag toEntity(Payload payload, FileUrlResolver files) => ActivityTag(
    id: payload['id'] as String,
    name: (payload['name'] as String?) ?? '',
    type: enumOf(TagType.values, payload['type']),
  );

  @override
  Payload toPayload(ActivityTag entity) => throw UnimplementedError('tags are written from the back office');
}

class SafetyInstructionMapper implements EntityMapper<SafetyInstruction> {
  const SafetyInstructionMapper();

  @override
  List<String> get relations => const [];

  @override
  SafetyInstruction toEntity(Payload payload, FileUrlResolver files) => SafetyInstruction(
    id: payload['id'] as String,
    name: (payload['name'] as String?) ?? '',
    description: (payload['description'] as String?) ?? '',
  );

  @override
  Payload toPayload(SafetyInstruction entity) =>
      throw UnimplementedError('safety instructions are written from the back office');
}

class ActivityWorkshopMapper implements EntityMapper<ActivityWorkshop> {
  const ActivityWorkshopMapper();

  static const _materials = ActivityMaterialMapper();

  @override
  List<String> get relations => ['materials', for (final relation in _materials.relations) 'materials.$relation'];

  @override
  ActivityWorkshop toEntity(Payload payload, FileUrlResolver files) => ActivityWorkshop(
    id: payload['id'] as String,
    name: (payload['name'] as String?) ?? '',
    theme: (payload['theme'] as String?) ?? '',
    challenges: (payload['challenges'] as String?) ?? '',
    adultsRequired: _intOf(payload['adults_required']),
    materials: toEntities(payload, 'materials', _materials, files),
  );

  @override
  Payload toPayload(ActivityWorkshop entity) =>
      throw UnimplementedError('workshops are written by the activity editor');
}

/// The columns stay flat and the entity groups them by family (ADR 0015): this is where the two
/// meet. The app reads activities only; writing them is the editor's (A04, A19), not built yet.
class ActivityMapper implements EntityMapper<ActivityData> {
  const ActivityMapper();

  static const _steps = StepMapper();
  static const _materials = ActivityMaterialMapper();
  static const _workshops = ActivityWorkshopMapper();
  static const _files = StepResourceMapper();
  static const _tags = ActivityTagMapper();
  static const _safety = SafetyInstructionMapper();

  // Its steps, materials, stations and files point at it: they are read through `_via_`.
  static const _stepsVia = 'activities_steps_via_activity';
  static const _materialsVia = 'activities_materials_via_activity';
  static const _workshopsVia = 'activities_workshops_via_activity';
  static const _filesVia = 'activities_files_via_activity';

  @override
  List<String> get relations => [
    _stepsVia,
    for (final relation in _steps.relations) '$_stepsVia.$relation',
    _materialsVia,
    for (final relation in _materials.relations) '$_materialsVia.$relation',
    _workshopsVia,
    for (final relation in _workshops.relations) '$_workshopsVia.$relation',
    _filesVia,
    'tags',
    'safety_instructions',
  ];

  @override
  ActivityData toEntity(Payload payload, FileUrlResolver files) {
    // One relation holds every tag: each family takes those of its kind.
    final allTags = toEntities(payload, 'tags', _tags, files);
    List<ActivityTag> tags(TagType type) => [
      for (final tag in allTags)
        if (tag.type == type) tag,
    ];

    return ActivityData(
      id: payload['id'] as String,
      name: (payload['name'] as String?) ?? '',
      summary: (payload['summary'] as String?) ?? '',
      description: (payload['description'] as String?) ?? '',
      notes: (payload['notes'] as String?) ?? '',
      state: enumOf(ActivityState.values, payload['state']) ?? ActivityState.draft,
      user: (payload['user'] as String?) ?? '',
      visualUrl: urlOfColumn(payload, 'visual', files),
      classification: ActivityClassification(
        format: enumOf(ActivityFormat.values, payload['format']),
        themes: tags(TagType.theme),
      ),
      imaginary: ActivityImaginary(
        rule: enumOf(ImaginaryRule.values, payload['imaginary_rule']),
        universes: tags(TagType.imaginary),
      ),
      audience: ActivityAudience(
        ageMin: rangeEndOf(payload['age_min']),
        ageMax: rangeEndOf(payload['age_max']),
        participantsMin: rangeEndOf(payload['participants_min']),
        participantsMax: rangeEndOf(payload['participants_max']),
        childrenPace: enumOf(ChildrenPace.values, payload['children_pace']),
      ),
      supervision: ActivitySupervision(hostsRequired: _intOf(payload['recommended_hosts_numbers'])),
      place: ActivityPlace(
        indoor: (payload['indoor'] as bool?) ?? false,
        outdoor: (payload['outdoor'] as bool?) ?? false,
        seasons: enumsOf(Season.values, payload['seasons']),
      ),
      safety: toEntities(payload, 'safety_instructions', _safety, files),
      pedagogy: ActivityPedagogy(goals: tags(TagType.goal)),
      steps: inStepOrder(toEntities(payload, _stepsVia, _steps, files)),
      materials: byName(toEntities(payload, _materialsVia, _materials, files), (material) => material.name),
      workshops: byName(toEntities(payload, _workshopsVia, _workshops, files), (workshop) => workshop.name),
      documents: byName(_documentsOf(payload, files), (document) => document.name),
    );
  }

  /// Its own files, to print before running it: those naming no step. A step's are read with it.
  List<StepResource> _documentsOf(Payload payload, FileUrlResolver files) {
    final records = ((payload['expand'] as Map?)?[_filesVia] as List?) ?? const [];
    return [
      for (final record in records)
        if ((((record as Map)['step'] as String?) ?? '').isEmpty) _files.toEntity(Payload.from(record), files),
    ];
  }

  @override
  Payload toPayload(ActivityData entity) => throw UnimplementedError('activities are written by the activity editor');
}

// ── The catalogue's filters ─────────────────────────────────────────────────────────────────

/// The range an activity is for — its ages or its participants — overlaps the one asked for. A
/// 0 in either column is unset: no limit on that side, so an activity with no upper age is for
/// every age from its lower one. A 0 lower bound is below any asked for, so it needs no case.
List<FilterNode> _rangesOverlap(String lower, String upper, int? min, int? max) => [
  if (min != null)
    FilterGroup([
      Filter(upper, min, operator: FilterOperator.greaterOrEquals, combine: FilterLogical.or),
      Filter(upper, 0, operator: FilterOperator.equals),
    ]),
  if (max != null) Filter(lower, max, operator: FilterOperator.lessOrEquals),
];

/// Inside or outside is a boolean column each: an activity can be both.
const _placeKindColumns = {PlaceKind.indoor: 'indoor', PlaceKind.outdoor: 'outdoor'};

/// A list of choices: any one value chosen is enough. Nothing chosen filters on nothing.
List<FilterNode> _anyOf(String column, FilterOperator operator, List<Enum> values) => [
  if (values.isNotEmpty) Filter(column, [for (final value in values) constantOf(value)], operator: operator),
];

/// The catalogue's search and filters as the backend reads them, every one of them required.
///
/// A multiple select is compared through `:each`: `seasons ?= 'SUMMER'` compares the whole stored
/// list and matches nothing, where `seasons:each ?= 'SUMMER'` matches an activity holding it.
FilterGroup catalogueFilterOf(CatalogueFilters filters, String search) {
  final searched = search.trim();

  return FilterGroup([
    if (searched.isNotEmpty) searchFilter(searched, ['name', 'description']),
    if (filters.ageBrackets.isNotEmpty)
      FilterGroup([
        for (final bracket in filters.ageBrackets)
          FilterGroup(_rangesOverlap('age_min', 'age_max', bracket.min, bracket.max), combine: FilterLogical.or),
      ]),
    ..._rangesOverlap('participants_min', 'participants_max', filters.participants, filters.participants),
    // A fiche saying nothing of its leaders holds a 0, which any number covers.
    if (filters.hosts case final hosts?)
      Filter('recommended_hosts_numbers', hosts, operator: FilterOperator.lessOrEquals),
    if (filters.playTime case final time?) ...[
      Filter('play_duration', time.min, operator: FilterOperator.greaterOrEquals),
      if (time.max case final max?) Filter('play_duration', max, operator: FilterOperator.lessOrEquals),
    ],
    if (filters.placeKind case final kind?) Filter(_placeKindColumns[kind]!, true, operator: FilterOperator.equals),
    ..._anyOf('format', FilterOperator.equals, filters.formats),
    if (filters.themes.isNotEmpty) Filter('tags:each', filters.themes, operator: FilterOperator.anyEquals),
    if (filters.childrenPace case final pace?)
      Filter('children_pace', constantOf(pace), operator: FilterOperator.equals),
  ]);
}
