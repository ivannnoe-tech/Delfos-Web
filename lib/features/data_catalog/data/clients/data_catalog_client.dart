import '../../../../core/network/api_client.dart';
import '../dto/dashboard_definition_dto.dart';
import '../dto/dataset_dto.dart';
import '../dto/list_response_dto.dart';
import '../dto/query_definition_dto.dart';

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
}
