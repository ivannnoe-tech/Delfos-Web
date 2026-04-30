import 'preview_table.dart';

class DashboardPreviewResult {
  const DashboardPreviewResult({
    required this.mode,
    required this.dashboardDefinitionId,
    required this.dashboardKey,
    required this.generatedAt,
    required this.widgets,
    required this.meta,
  });

  final String mode;
  final String dashboardDefinitionId;
  final String dashboardKey;
  final String generatedAt;
  final List<DashboardPreviewWidget> widgets;
  final Map<String, Object?> meta;
}

class DashboardPreviewWidget {
  const DashboardPreviewWidget({
    required this.widgetKey,
    required this.title,
    required this.type,
    required this.status,
    required this.visualization,
    required this.data,
    this.queryDefinitionId,
    this.reason,
  });

  final String widgetKey;
  final String title;
  final String type;
  final String? queryDefinitionId;
  final String status;
  final String? reason;
  final Map<String, Object?> visualization;
  final PreviewTableData data;

  bool get isDegraded => status == 'degraded';
}
