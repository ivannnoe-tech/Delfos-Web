import '../../domain/dashboard_definition.dart';
import '../../domain/dashboard_preview_result.dart';
import '../../domain/dataset.dart';
import '../../domain/preview_table.dart';
import '../../domain/query_definition.dart';
import '../../domain/query_preview_result.dart';
import '../dto/dashboard_definition_dto.dart';
import '../dto/dashboard_preview_result_dto.dart';
import '../dto/dataset_dto.dart';
import '../dto/preview_table_dto.dart';
import '../dto/query_definition_dto.dart';
import '../dto/query_preview_result_dto.dart';

extension DatasetDtoMapper on DatasetDto {
  Dataset toDomain() {
    return Dataset(
      id: id,
      tenantId: tenantId,
      connectionId: connectionId,
      datasetKey: datasetKey,
      name: name,
      description: description,
      status: status,
      sourceType: sourceType,
      refreshMode: refreshMode,
      schemaMode: schemaMode,
      fieldCount: fields.length,
      fields: fields,
      primaryKeyFields: primaryKeyFields,
      timeField: timeField,
      tags: tags,
      metadata: metadata,
      settings: settings,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

extension QueryDefinitionDtoMapper on QueryDefinitionDto {
  QueryDefinition toDomain() {
    return QueryDefinition(
      id: id,
      tenantId: tenantId,
      datasetId: datasetId,
      queryKey: queryKey,
      name: name,
      description: description,
      status: status,
      type: type,
      metricCount: metrics.length,
      dimensionCount: dimensions.length,
      filterCount: filters.length,
      metrics: metrics,
      dimensions: dimensions,
      filters: filters,
      sorts: sorts,
      defaultLimit: defaultLimit,
      timeField: timeField,
      allowedGranularities: allowedGranularities,
      tags: tags,
      metadata: metadata,
      settings: settings,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

extension DashboardDefinitionDtoMapper on DashboardDefinitionDto {
  DashboardDefinition toDomain() {
    return DashboardDefinition(
      id: id,
      tenantId: tenantId,
      dashboardKey: dashboardKey,
      name: name,
      description: description,
      status: status,
      visibility: visibility,
      sectionCount: sections.length,
      widgetCount: widgets.length,
      filterCount: filters.length,
      layout: layout,
      sections: sections,
      widgets: widgets,
      filters: filters,
      tags: tags,
      metadata: metadata,
      settings: settings,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

extension PreviewColumnDtoMapper on PreviewColumnDto {
  PreviewColumn toDomain() {
    return PreviewColumn(key: key, label: label, type: type);
  }
}

extension PreviewTableDtoMapper on PreviewTableDto {
  PreviewTableData toDomain() {
    return PreviewTableData(
      columns: columns.map((c) => c.toDomain()).toList(growable: false),
      rows: rows,
    );
  }
}

extension QueryPreviewResultDtoMapper on QueryPreviewResultDto {
  QueryPreviewResult toDomain() {
    return QueryPreviewResult(
      mode: mode,
      queryDefinitionId: queryDefinitionId,
      queryKey: queryKey,
      generatedAt: generatedAt,
      columns: columns.map((c) => c.toDomain()).toList(growable: false),
      rows: rows,
      meta: meta,
    );
  }
}

extension DashboardPreviewWidgetDtoMapper on DashboardPreviewWidgetDto {
  DashboardPreviewWidget toDomain() {
    return DashboardPreviewWidget(
      widgetKey: widgetKey,
      title: title,
      type: type,
      queryDefinitionId: queryDefinitionId,
      status: status,
      reason: reason,
      visualization: visualization,
      data: data.toDomain(),
    );
  }
}

extension DashboardPreviewResultDtoMapper on DashboardPreviewResultDto {
  DashboardPreviewResult toDomain() {
    return DashboardPreviewResult(
      mode: mode,
      dashboardDefinitionId: dashboardDefinitionId,
      dashboardKey: dashboardKey,
      generatedAt: generatedAt,
      widgets: widgets.map((w) => w.toDomain()).toList(growable: false),
      meta: meta,
    );
  }
}
