class FieldMappingDto {
  const FieldMappingDto({
    required this.id,
    required this.tenantId,
    required this.datasetKey,
    required this.sourcePath,
    required this.targetField,
    required this.targetType,
    required this.required,
    required this.status,
    this.connectionId,
    this.transform,
    this.createdAt,
    this.updatedAt,
  });

  factory FieldMappingDto.fromJson(Map<String, Object?> json) {
    return FieldMappingDto(
      id: _readString(json, 'id'),
      tenantId: _readString(json, 'tenantId'),
      connectionId: _readOptionalString(json, 'connectionId'),
      datasetKey: _readString(json, 'datasetKey', fallback: 'unknown'),
      sourcePath: _readString(json, 'sourcePath'),
      targetField: _readString(json, 'targetField'),
      targetType: _readString(json, 'targetType', fallback: 'unknown'),
      required: _readBool(json, 'required'),
      transform: _readOptionalString(json, 'transform'),
      status: _readString(json, 'status', fallback: 'unknown'),
      createdAt: _readOptionalString(json, 'createdAt'),
      updatedAt: _readOptionalString(json, 'updatedAt'),
    );
  }

  final String id;
  final String tenantId;
  final String? connectionId;
  final String datasetKey;
  final String sourcePath;
  final String targetField;
  final String targetType;
  final bool required;
  final String? transform;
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
