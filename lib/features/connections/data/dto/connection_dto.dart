class ConnectionDto {
  const ConnectionDto({
    required this.id,
    required this.tenantId,
    required this.name,
    required this.type,
    required this.baseUrl,
    required this.authType,
    required this.hasCredentialReference,
    required this.allowedHeaders,
    required this.metadata,
    required this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory ConnectionDto.fromJson(Map<String, Object?> json) {
    return ConnectionDto(
      id: _readString(json, 'id'),
      tenantId: _readString(json, 'tenantId'),
      name: _readString(json, 'name'),
      type: _readString(json, 'type', fallback: 'unknown'),
      baseUrl: _readString(json, 'baseUrl'),
      authType: _readString(json, 'authType', fallback: 'none'),
      hasCredentialReference: _readBool(json, 'hasCredentialReference'),
      allowedHeaders: _readStringList(json, 'allowedHeaders'),
      metadata: _readMap(json, 'metadata'),
      status: _readString(json, 'status', fallback: 'unknown'),
      createdAt: _readOptionalString(json, 'createdAt'),
      updatedAt: _readOptionalString(json, 'updatedAt'),
    );
  }

  final String id;
  final String tenantId;
  final String name;
  final String type;
  final String baseUrl;
  final String authType;
  final bool hasCredentialReference;
  final List<String> allowedHeaders;
  final Map<String, Object?> metadata;
  final String status;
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

bool _readBool(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is bool) {
    return value;
  }
  return false;
}

List<String> _readStringList(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! List) {
    return const [];
  }

  return value.whereType<String>().toList(growable: false);
}

Map<String, Object?> _readMap(Map<String, Object?> json, String key) {
  return _normalizeMap(json[key]);
}

Map<String, Object?> _normalizeMap(Object? value) {
  if (value is! Map) {
    return const {};
  }

  return {
    for (final entry in value.entries) entry.key.toString(): entry.value,
  };
}
