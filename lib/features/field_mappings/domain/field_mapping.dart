class FieldMapping {
  const FieldMapping({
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

  String get shortId {
    if (id.length <= 10) {
      return id;
    }

    return '${id.substring(0, 6)}...${id.substring(id.length - 4)}';
  }

  String get safeSourcePath => sanitizeMappingValue(sourcePath);

  String get safeTargetField => sanitizeMappingValue(targetField);

  bool get canDeactivate => status != 'inactive';
}

class FieldMappingDraft {
  const FieldMappingDraft({
    required this.tenantId,
    required this.datasetKey,
    required this.sourcePath,
    required this.targetField,
    required this.targetType,
    required this.required,
    required this.status,
    this.connectionId,
    this.transform,
  });

  final String tenantId;
  final String? connectionId;
  final String datasetKey;
  final String sourcePath;
  final String targetField;
  final String targetType;
  final bool required;
  final String? transform;
  final String status;
}

class FieldMappingUpdate {
  const FieldMappingUpdate({
    this.connectionId,
    this.datasetKey,
    this.sourcePath,
    this.targetField,
    this.targetType,
    this.required,
    this.transform,
    this.status,
  });

  final String? connectionId;
  final String? datasetKey;
  final String? sourcePath;
  final String? targetField;
  final String? targetType;
  final bool? required;
  final String? transform;
  final String? status;
}

String sanitizeMappingValue(String value) {
  final normalized = value.trim();
  if (normalized.isEmpty) {
    return '-';
  }
  if (looksSensitiveMappingValue(normalized)) {
    return '[valor omitido]';
  }
  return normalized;
}

bool looksSensitiveMappingValue(String value) {
  final normalized = value.toLowerCase();
  return normalized.contains('secret') ||
      normalized.contains('token') ||
      normalized.contains('password') ||
      normalized.contains('passwd') ||
      normalized.contains('api_key') ||
      normalized.contains('apikey') ||
      normalized.contains('clientsecret') ||
      normalized.contains('client_secret') ||
      normalized.contains('private_key') ||
      normalized.contains('authorization');
}
