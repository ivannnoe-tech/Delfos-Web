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
  final int? defaultLimit;
  final String? timeField;
  final List<String> tags;
  final String? createdAt;
  final String? updatedAt;
}
