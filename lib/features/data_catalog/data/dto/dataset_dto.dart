class DatasetDto {
  const DatasetDto({
    required this.id,
    required this.tenantId,
    required this.datasetKey,
    required this.name,
    required this.status,
    required this.sourceType,
    required this.refreshMode,
    required this.schemaMode,
    required this.fields,
    required this.primaryKeyFields,
    required this.tags,
    required this.metadata,
    required this.settings,
    this.description,
    this.connectionId,
    this.timeField,
    this.createdAt,
    this.updatedAt,
  });

  factory DatasetDto.fromJson(Map<String, Object?> json) {
    return DatasetDto(
      id: _readString(json, 'id'),
      tenantId: _readString(json, 'tenantId'),
      connectionId: _readOptionalString(json, 'connectionId'),
      datasetKey: _readString(json, 'datasetKey'),
      name: _readString(json, 'name'),
      description: _readOptionalString(json, 'description'),
      status: _readString(json, 'status', fallback: 'unknown'),
      sourceType: _readString(json, 'sourceType', fallback: 'unknown'),
      refreshMode: _readString(json, 'refreshMode', fallback: 'unknown'),
      schemaMode: _readString(json, 'schemaMode', fallback: 'unknown'),
      fields: _readMapList(json, 'fields'),
      primaryKeyFields: _readStringList(json, 'primaryKeyFields'),
      timeField: _readOptionalString(json, 'timeField'),
      tags: _readStringList(json, 'tags'),
      metadata: _readMap(json, 'metadata'),
      settings: _readMap(json, 'settings'),
      createdAt: _readOptionalString(json, 'createdAt'),
      updatedAt: _readOptionalString(json, 'updatedAt'),
    );
  }

  final String id;
  final String tenantId;
  final String? connectionId;
  final String datasetKey;
  final String name;
  final String? description;
  final String status;
  final String sourceType;
  final String refreshMode;
  final String schemaMode;
  final List<Map<String, Object?>> fields;
  final List<String> primaryKeyFields;
  final String? timeField;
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
