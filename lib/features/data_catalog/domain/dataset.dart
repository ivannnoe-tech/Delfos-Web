class Dataset {
  const Dataset({
    required this.id,
    required this.tenantId,
    required this.datasetKey,
    required this.name,
    required this.status,
    required this.sourceType,
    required this.refreshMode,
    required this.schemaMode,
    required this.fieldCount,
    required this.tags,
    this.fields = const [],
    this.primaryKeyFields = const [],
    this.metadata = const {},
    this.settings = const {},
    this.description,
    this.connectionId,
    this.timeField,
    this.createdAt,
    this.updatedAt,
  });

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
  final int fieldCount;
  final List<Map<String, Object?>> fields;
  final List<String> primaryKeyFields;
  final String? timeField;
  final List<String> tags;
  final Map<String, Object?> metadata;
  final Map<String, Object?> settings;
  final String? createdAt;
  final String? updatedAt;
}
