class QueryDefinitionDto {
  const QueryDefinitionDto({
    required this.id,
    required this.tenantId,
    required this.datasetId,
    required this.queryKey,
    required this.name,
    required this.status,
    required this.type,
    required this.metrics,
    required this.dimensions,
    required this.filters,
    required this.sorts,
    required this.allowedGranularities,
    required this.tags,
    required this.metadata,
    required this.settings,
    this.description,
    this.defaultLimit,
    this.timeField,
    this.createdAt,
    this.updatedAt,
  });

  factory QueryDefinitionDto.fromJson(Map<String, Object?> json) {
    return QueryDefinitionDto(
      id: _readString(json, 'id'),
      tenantId: _readString(json, 'tenantId'),
      datasetId: _readString(json, 'datasetId'),
      queryKey: _readString(json, 'queryKey'),
      name: _readString(json, 'name'),
      description: _readOptionalString(json, 'description'),
      status: _readString(json, 'status', fallback: 'unknown'),
      type: _readString(json, 'type', fallback: 'unknown'),
      metrics: _readMapList(json, 'metrics'),
      dimensions: _readMapList(json, 'dimensions'),
      filters: _readMapList(json, 'filters'),
      sorts: _readMapList(json, 'sorts'),
      defaultLimit: _readInt(json, 'defaultLimit'),
      timeField: _readOptionalString(json, 'timeField'),
      allowedGranularities: _readStringList(json, 'allowedGranularities'),
      tags: _readStringList(json, 'tags'),
      metadata: _readMap(json, 'metadata'),
      settings: _readMap(json, 'settings'),
      createdAt: _readOptionalString(json, 'createdAt'),
      updatedAt: _readOptionalString(json, 'updatedAt'),
    );
  }

  final String id;
  final String tenantId;
  final String datasetId;
  final String queryKey;
  final String name;
  final String? description;
  final String status;
  final String type;
  final List<Map<String, Object?>> metrics;
  final List<Map<String, Object?>> dimensions;
  final List<Map<String, Object?>> filters;
  final List<Map<String, Object?>> sorts;
  final int? defaultLimit;
  final String? timeField;
  final List<String> allowedGranularities;
  final List<String> tags;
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

int? _readInt(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  return null;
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
