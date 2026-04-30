import 'preview_table_dto.dart';
import 'preview_value_reader.dart';

class DashboardPreviewResultDto {
  const DashboardPreviewResultDto({
    required this.mode,
    required this.dashboardDefinitionId,
    required this.dashboardKey,
    required this.generatedAt,
    required this.widgets,
    required this.meta,
  });

  factory DashboardPreviewResultDto.fromJson(Map<String, Object?> json) {
    return DashboardPreviewResultDto(
      mode: readString(json, 'mode'),
      dashboardDefinitionId: readString(json, 'dashboardDefinitionId'),
      dashboardKey: readString(json, 'dashboardKey'),
      generatedAt: readString(json, 'generatedAt'),
      widgets: readMapList(json, 'widgets')
          .map(DashboardPreviewWidgetDto.fromJson)
          .toList(growable: false),
      meta: readMap(json['meta']),
    );
  }

  final String mode;
  final String dashboardDefinitionId;
  final String dashboardKey;
  final String generatedAt;
  final List<DashboardPreviewWidgetDto> widgets;
  final Map<String, Object?> meta;
}

class DashboardPreviewWidgetDto {
  const DashboardPreviewWidgetDto({
    required this.widgetKey,
    required this.title,
    required this.type,
    required this.status,
    required this.visualization,
    required this.data,
    this.queryDefinitionId,
    this.reason,
  });

  factory DashboardPreviewWidgetDto.fromJson(Map<String, Object?> json) {
    return DashboardPreviewWidgetDto(
      widgetKey: readString(json, 'widgetKey'),
      title: readString(json, 'title'),
      type: readString(json, 'type', fallback: 'unknown'),
      queryDefinitionId: readOptionalString(json, 'queryDefinitionId'),
      status: readString(json, 'status', fallback: 'unknown'),
      reason: readOptionalString(json, 'reason'),
      visualization: readMap(json['visualization']),
      data: PreviewTableDto.fromJson(readMap(json['data'])),
    );
  }

  final String widgetKey;
  final String title;
  final String type;
  final String? queryDefinitionId;
  final String status;
  final String? reason;
  final Map<String, Object?> visualization;
  final PreviewTableDto data;
}
