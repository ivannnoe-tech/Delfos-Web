class QueryDefinition {
  const QueryDefinition({
    required this.id,
    required this.tenantId,
    required this.datasetId,
    required this.queryKey,
    required this.name,
    required this.status,
    required this.type,
    required this.metricCount,
    required this.dimensionCount,
    required this.filterCount,
    required this.tags,
    this.metrics = const [],
    this.dimensions = const [],
    this.filters = const [],
    this.sorts = const [],
    this.allowedGranularities = const [],
    this.metadata = const {},
    this.settings = const {},
    this.description,
    this.defaultLimit,
    this.timeField,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String tenantId;
  final String datasetId;
  final String queryKey;
  final String name;
  final String? description;
  final String status;
  final String type;
  final int metricCount;
  final int dimensionCount;
  final int filterCount;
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

class QueryDefinitionDraft {
  const QueryDefinitionDraft({
    required this.tenantId,
    required this.datasetId,
    required this.queryKey,
    required this.name,
    required this.status,
    required this.type,
    this.description,
    this.metrics = const [],
    this.dimensions = const [],
    this.filters = const [],
    this.sorts = const [],
    this.defaultLimit,
    this.timeField,
    this.allowedGranularities = const [],
    this.tags = const [],
    this.metadata = const {},
    this.settings = const {},
  });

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
}

class QueryDefinitionUpdate {
  const QueryDefinitionUpdate({
    this.datasetId,
    this.queryKey,
    this.name,
    this.description,
    this.status,
    this.type,
    this.metrics,
    this.dimensions,
    this.filters,
    this.sorts,
    this.defaultLimit,
    this.timeField,
    this.allowedGranularities,
    this.tags,
    this.metadata,
    this.settings,
  });

  final String? datasetId;
  final String? queryKey;
  final String? name;
  final String? description;
  final String? status;
  final String? type;
  final List<Map<String, Object?>>? metrics;
  final List<Map<String, Object?>>? dimensions;
  final List<Map<String, Object?>>? filters;
  final List<Map<String, Object?>>? sorts;
  final int? defaultLimit;
  final String? timeField;
  final List<String>? allowedGranularities;
  final List<String>? tags;
  final Map<String, Object?>? metadata;
  final Map<String, Object?>? settings;
}
