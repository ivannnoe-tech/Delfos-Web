import '../../domain/dashboard_definition.dart';
import '../../domain/dataset.dart';
import '../../domain/query_definition.dart';
import '../dto/dashboard_definition_dto.dart';
import '../dto/dataset_dto.dart';
import '../dto/query_definition_dto.dart';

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
      timeField: timeField,
      tags: tags,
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
      defaultLimit: defaultLimit,
      timeField: timeField,
      tags: tags,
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
      tags: tags,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
