class ReportDefinition {
  const ReportDefinition({
    required this.id,
    required this.tenantId,
    required this.reportKey,
    required this.name,
    required this.status,
    required this.visibility,
    required this.sectionCount,
    required this.blockCount,
    required this.filterCount,
    required this.parameterCount,
    required this.tags,
    this.description,
    this.queryDefinitionId,
    this.dashboardDefinitionId,
    this.layout = const {},
    this.sections = const [],
    this.blocks = const [],
    this.filters = const [],
    this.parameters = const [],
    this.exportOptions = const {},
    this.metadata = const {},
    this.settings = const {},
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String tenantId;
  final String reportKey;
  final String name;
  final String? description;
  final String status;
  final String visibility;
  final String? queryDefinitionId;
  final String? dashboardDefinitionId;
  final int sectionCount;
  final int blockCount;
  final int filterCount;
  final int parameterCount;
  final Map<String, Object?> layout;
  final List<Map<String, Object?>> sections;
  final List<Map<String, Object?>> blocks;
  final List<Map<String, Object?>> filters;
  final List<Map<String, Object?>> parameters;
  final Map<String, Object?> exportOptions;
  final List<String> tags;
  final Map<String, Object?> metadata;
  final Map<String, Object?> settings;
  final String? createdAt;
  final String? updatedAt;
}

class ReportDefinitionDraft {
  const ReportDefinitionDraft({
    required this.tenantId,
    required this.reportKey,
    required this.name,
    required this.status,
    required this.visibility,
    required this.layout,
    required this.sections,
    required this.blocks,
    required this.filters,
    required this.parameters,
    required this.exportOptions,
    required this.tags,
    required this.metadata,
    required this.settings,
    this.description,
    this.queryDefinitionId,
    this.dashboardDefinitionId,
  });

  final String tenantId;
  final String reportKey;
  final String name;
  final String? description;
  final String status;
  final String visibility;
  final String? queryDefinitionId;
  final String? dashboardDefinitionId;
  final Map<String, Object?> layout;
  final List<Map<String, Object?>> sections;
  final List<Map<String, Object?>> blocks;
  final List<Map<String, Object?>> filters;
  final List<Map<String, Object?>> parameters;
  final Map<String, Object?> exportOptions;
  final List<String> tags;
  final Map<String, Object?> metadata;
  final Map<String, Object?> settings;
}

class ReportDefinitionUpdate {
  const ReportDefinitionUpdate({
    this.reportKey,
    this.name,
    this.description,
    this.status,
    this.visibility,
    this.queryDefinitionId,
    this.dashboardDefinitionId,
    this.layout,
    this.sections,
    this.blocks,
    this.filters,
    this.parameters,
    this.exportOptions,
    this.tags,
    this.metadata,
    this.settings,
  });

  final String? reportKey;
  final String? name;
  final String? description;
  final String? status;
  final String? visibility;
  final String? queryDefinitionId;
  final String? dashboardDefinitionId;
  final Map<String, Object?>? layout;
  final List<Map<String, Object?>>? sections;
  final List<Map<String, Object?>>? blocks;
  final List<Map<String, Object?>>? filters;
  final List<Map<String, Object?>>? parameters;
  final Map<String, Object?>? exportOptions;
  final List<String>? tags;
  final Map<String, Object?>? metadata;
  final Map<String, Object?>? settings;
}
