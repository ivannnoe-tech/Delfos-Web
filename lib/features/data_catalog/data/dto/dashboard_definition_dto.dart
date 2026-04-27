class DashboardDefinitionDto {
  const DashboardDefinitionDto({
    required this.id,
    required this.tenantId,
    required this.dashboardKey,
    required this.name,
    required this.status,
    required this.visibility,
    required this.sections,
    required this.widgets,
    required this.filters,
    required this.tags,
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
      sections: _readList(json, 'sections'),
      widgets: _readList(json, 'widgets'),
      filters: _readList(json, 'filters'),
      tags: _readStringList(json, 'tags'),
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
  final List<Object?> sections;
  final List<Object?> widgets;
  final List<Object?> filters;
  final List<String> tags;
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
