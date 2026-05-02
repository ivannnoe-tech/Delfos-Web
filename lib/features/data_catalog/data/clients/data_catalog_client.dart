import '../../../../core/network/api_client.dart';
import '../dto/dashboard_definition_dto.dart';
import '../dto/dashboard_preview_result_dto.dart';
import '../dto/dataset_dto.dart';
import '../dto/list_response_dto.dart';
import '../dto/query_definition_dto.dart';
import '../dto/query_preview_result_dto.dart';

class DataCatalogClient {
  const DataCatalogClient(this._apiClient);

  final ApiClient _apiClient;

  Future<ListResponseDto<DatasetDto>> fetchDatasets({
    required String tenantId,
  }) async {
    final response = await _apiClient.get(
      '/api/v1/datasets',
      queryParameters: {'tenantId': tenantId},
    );

    return ListResponseDto.fromJson(response.data, DatasetDto.fromJson);
  }

  Future<DatasetDto> fetchDatasetById({
    required String tenantId,
    required String datasetId,
  }) async {
    final response = await _apiClient.get(
      '/api/v1/datasets/$datasetId',
      queryParameters: {'tenantId': tenantId},
    );

    return DatasetDto.fromJson(response.data as Map<String, Object?>);
  }

  Future<ListResponseDto<QueryDefinitionDto>> fetchQueryDefinitions({
    required String tenantId,
  }) async {
    final response = await _apiClient.get(
      '/api/v1/query-definitions',
      queryParameters: {'tenantId': tenantId},
    );

    return ListResponseDto.fromJson(
      response.data,
      QueryDefinitionDto.fromJson,
    );
  }

  Future<QueryDefinitionDto> fetchQueryDefinitionById({
    required String tenantId,
    required String queryDefinitionId,
  }) async {
    final response = await _apiClient.get(
      '/api/v1/query-definitions/$queryDefinitionId',
      queryParameters: {'tenantId': tenantId},
    );

    return QueryDefinitionDto.fromJson(response.data as Map<String, Object?>);
  }

  Future<QueryDefinitionDto> createQueryDefinition({
    required Map<String, Object?> data,
  }) async {
    final response = await _apiClient.post(
      '/api/v1/query-definitions',
      data: data,
    );

    return QueryDefinitionDto.fromJson(response.data as Map<String, Object?>);
  }

  Future<QueryDefinitionDto> updateQueryDefinition({
    required String tenantId,
    required String queryDefinitionId,
    required Map<String, Object?> data,
  }) async {
    final response = await _apiClient.patch(
      '/api/v1/query-definitions/$queryDefinitionId',
      queryParameters: {'tenantId': tenantId},
      data: data,
    );

    return QueryDefinitionDto.fromJson(response.data as Map<String, Object?>);
  }

  Future<void> archiveQueryDefinition({
    required String tenantId,
    required String queryDefinitionId,
  }) async {
    await _apiClient.delete(
      '/api/v1/query-definitions/$queryDefinitionId',
      queryParameters: {'tenantId': tenantId},
    );
  }

  Future<ListResponseDto<DashboardDefinitionDto>> fetchDashboardDefinitions({
    required String tenantId,
  }) async {
    final response = await _apiClient.get(
      '/api/v1/dashboard-definitions',
      queryParameters: {'tenantId': tenantId},
    );

    return ListResponseDto.fromJson(
      response.data,
      DashboardDefinitionDto.fromJson,
    );
  }

  Future<DashboardDefinitionDto> createDashboardDefinition({
    required Map<String, Object?> data,
  }) async {
    final response = await _apiClient.post(
      '/api/v1/dashboard-definitions',
      data: data,
    );

    return DashboardDefinitionDto.fromJson(
      response.data as Map<String, Object?>,
    );
  }

  Future<DashboardDefinitionDto> updateDashboardDefinition({
    required String tenantId,
    required String dashboardDefinitionId,
    required Map<String, Object?> data,
  }) async {
    final response = await _apiClient.patch(
      '/api/v1/dashboard-definitions/$dashboardDefinitionId',
      queryParameters: {'tenantId': tenantId},
      data: data,
    );

    return DashboardDefinitionDto.fromJson(
      response.data as Map<String, Object?>,
    );
  }

  Future<void> archiveDashboardDefinition({
    required String tenantId,
    required String dashboardDefinitionId,
  }) async {
    await _apiClient.delete(
      '/api/v1/dashboard-definitions/$dashboardDefinitionId',
      queryParameters: {'tenantId': tenantId},
    );
  }

  Future<QueryPreviewResultDto> fetchQueryPreview({
    required String tenantId,
    required String queryDefinitionId,
    int? rowLimit,
  }) async {
    final response = await _apiClient.post(
      '/api/v1/query-definitions/$queryDefinitionId/preview',
      queryParameters: {'tenantId': tenantId},
      data: {
        if (rowLimit != null) 'rowLimit': rowLimit,
      },
    );

    return QueryPreviewResultDto.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  Future<DashboardPreviewResultDto> fetchDashboardPreview({
    required String tenantId,
    required String dashboardDefinitionId,
    int? rowLimitPerWidget,
  }) async {
    final response = await _apiClient.post(
      '/api/v1/dashboard-definitions/$dashboardDefinitionId/preview',
      queryParameters: {'tenantId': tenantId},
      data: {
        if (rowLimitPerWidget != null) 'rowLimitPerWidget': rowLimitPerWidget,
      },
    );

    return DashboardPreviewResultDto.fromJson(
      response.data as Map<String, dynamic>,
    );
  }
}
