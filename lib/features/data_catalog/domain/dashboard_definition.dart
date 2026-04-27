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
  final List<String> tags;
  final String? createdAt;
  final String? updatedAt;
}
