class DashboardDefinitionDto {
  const DashboardDefinitionDto({
    required this.id,
    required this.tenantId,
    required this.dashboardKey,
    required this.name,
    required this.status,
    required this.visibility,
    required this.layout,
    required this.sections,
    required this.widgets,
    required this.filters,
    required this.tags,
    required this.metadata,
    required this.settings,
    this.description,
    this.createdAt,
    this.updatedAt,
  });

  factory DashboardDefinitionDto.fromJson(Map<String, Object?> json) {
    return DashboardDefinitionDto(
      id: _readString(json, 'id'),
      tenantId: _readString(json, 'tenantId'),
      dashboardKey: _readString(json, 'dashboardKey'),
      name: _readString(json, 'name'),
      description: _readOptionalString(json, 'description'),
      status: _readString(json, 'status', fallback: 'unknown'),
      visibility: _readString(json, 'visibility', fallback: 'unknown'),
      layout: _readMap(json, 'layout'),
      sections: _readMapList(json, 'sections'),
      widgets: _readMapList(json, 'widgets'),
      filters: _readMapList(json, 'filters'),
      tags: _readStringList(json, 'tags'),
      metadata: _readMap(json, 'metadata'),
      settings: _readMap(json, 'settings'),
      createdAt: _readOptionalString(json, 'createdAt'),
      updatedAt: _readOptionalString(json, 'updatedAt'),
    );
  }

  final String id;
  final String tenantId;
  final String dashboardKey;
  final String name;
  final String? description;
  final String status;
  final String visibility;
  final Map<String, Object?> layout;
  final List<Map<String, Object?>> sections;
  final List<Map<String, Object?>> widgets;
  final List<Map<String, Object?>> filters;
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
