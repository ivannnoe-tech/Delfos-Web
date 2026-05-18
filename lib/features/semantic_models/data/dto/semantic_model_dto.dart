class SemanticModelDto {
  const SemanticModelDto({
    required this.id,
    required this.tenantId,
    required this.modelKey,
    required this.name,
    required this.status,
    required this.datasetKeys,
    required this.tags,
    required this.measures,
    required this.dimensions,
    required this.glossaryTerms,
    required this.quality,
    required this.metadata,
    required this.settings,
    this.description,
    this.owner,
    this.steward,
    this.certificationOwner,
    this.createdAt,
    this.updatedAt,
  });

  factory SemanticModelDto.fromJson(Map<String, Object?> json) {
    return SemanticModelDto(
      id: _readString(json, 'id'),
      tenantId: _readString(json, 'tenantId'),
      modelKey: _readString(json, 'modelKey'),
      name: _readString(json, 'name'),
      description: _readOptionalString(json, 'description'),
      status: _readString(json, 'status', fallback: 'unknown'),
      datasetKeys: _readStringList(json, 'datasetKeys'),
      owner: _readOptionalString(json, 'owner'),
      steward: _readOptionalString(json, 'steward'),
      certificationOwner: _readOptionalString(json, 'certificationOwner'),
      tags: _readStringList(json, 'tags'),
      measures: _readMapList(json, 'measures'),
      dimensions: _readMapList(json, 'dimensions'),
      glossaryTerms: _readMapList(json, 'glossaryTerms'),
      quality: _readMap(json, 'quality'),
      metadata: _readMap(json, 'metadata'),
      settings: _readMap(json, 'settings'),
      createdAt: _readOptionalString(json, 'createdAt'),
      updatedAt: _readOptionalString(json, 'updatedAt'),
    );
  }

  final String id;
  final String tenantId;
  final String modelKey;
  final String name;
  final String? description;
  final String status;
  final List<String> datasetKeys;
  final String? owner;
  final String? steward;
  final String? certificationOwner;
  final List<String> tags;
  final List<Map<String, Object?>> measures;
  final List<Map<String, Object?>> dimensions;
  final List<Map<String, Object?>> glossaryTerms;
  final Map<String, Object?> quality;
  final Map<String, Object?> metadata;
  final Map<String, Object?> settings;
  final String? createdAt;
  final String? updatedAt;
}

String _readString(
  Map<String, Object?> json,
  String key, {
  String fallback = '',
}) {
  final value = json[key];
  if (value is String && value.trim().isNotEmpty) {
    return value;
  }
  return fallback;
}

String? _readOptionalString(Map<String, Object?> json, String key) {
  final value = _readString(json, key);
  return value.isEmpty ? null : value;
}

List<Object?> _readList(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is List) {
    return value;
  }
  return const [];
}

List<String> _readStringList(Map<String, Object?> json, String key) {
  return _readList(json, key).whereType<String>().toList(growable: false);
}

Map<String, Object?> _readMap(Map<String, Object?> json, String key) {
  return _normalizeMap(json[key]);
}

List<Map<String, Object?>> _readMapList(Map<String, Object?> json, String key) {
  return _readList(json, key)
      .map(_normalizeMap)
      .where((item) => item.isNotEmpty)
      .toList(growable: false);
}

Map<String, Object?> _normalizeMap(Object? value) {
  if (value is! Map) {
    return const {};
  }

  return {
    for (final entry in value.entries)
      entry.key.toString(): _normalizeValue(entry.value),
  };
}

Object? _normalizeValue(Object? value) {
  if (value is Map) {
    return _normalizeMap(value);
  }
  if (value is List) {
    return value.map(_normalizeValue).toList(growable: false);
  }
  return value;
}
