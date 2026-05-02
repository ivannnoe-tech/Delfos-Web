class DashboardDefinition {
  const DashboardDefinition({
    required this.id,
    required this.tenantId,
    required this.dashboardKey,
    required this.name,
    required this.status,
    required this.visibility,
    required this.sectionCount,
    required this.widgetCount,
    required this.filterCount,
    required this.tags,
    this.layout = const {},
    this.sections = const [],
    this.widgets = const [],
    this.filters = const [],
    this.metadata = const {},
    this.settings = const {},
    this.description,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String tenantId;
  final String dashboardKey;
  final String name;
  final String? description;
  final String status;
  final String visibility;
  final int sectionCount;
  final int widgetCount;
  final int filterCount;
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

class DashboardDefinitionDraft {
  const DashboardDefinitionDraft({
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
  });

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
}

class DashboardDefinitionUpdate {
  const DashboardDefinitionUpdate({
    this.dashboardKey,
    this.name,
    this.description,
    this.status,
    this.visibility,
    this.layout,
    this.sections,
    this.widgets,
    this.filters,
    this.tags,
    this.metadata,
    this.settings,
  });

  final String? dashboardKey;
  final String? name;
  final String? description;
  final String? status;
  final String? visibility;
  final Map<String, Object?>? layout;
  final List<Map<String, Object?>>? sections;
  final List<Map<String, Object?>>? widgets;
  final List<Map<String, Object?>>? filters;
  final List<String>? tags;
  final Map<String, Object?>? metadata;
  final Map<String, Object?>? settings;
}
