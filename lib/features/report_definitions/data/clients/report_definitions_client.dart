import '../../../../core/network/api_client.dart';
import '../dto/report_definition_dto.dart';
import '../dto/report_definition_list_response_dto.dart';

class ReportDefinitionsClient {
  const ReportDefinitionsClient(this._apiClient);

  final ApiClient _apiClient;

  Future<ReportDefinitionListResponseDto<ReportDefinitionDto>>
      fetchReportDefinitions({
    required String tenantId,
  }) async {
    final response = await _apiClient.get(
      '/api/v1/report-definitions',
      queryParameters: {'tenantId': tenantId},
    );

    return ReportDefinitionListResponseDto.fromJson(
      response.data,
      ReportDefinitionDto.fromJson,
    );
  }

  Future<ReportDefinitionDto> fetchReportDefinitionById({
    required String tenantId,
    required String reportDefinitionId,
  }) async {
    final response = await _apiClient.get(
      '/api/v1/report-definitions/$reportDefinitionId',
      queryParameters: {'tenantId': tenantId},
    );

    return ReportDefinitionDto.fromJson(response.data as Map<String, Object?>);
  }

  Future<ReportDefinitionDto> createReportDefinition({
    required Map<String, Object?> data,
  }) async {
    final response = await _apiClient.post(
      '/api/v1/report-definitions',
      data: data,
    );

    return ReportDefinitionDto.fromJson(response.data as Map<String, Object?>);
  }

  Future<ReportDefinitionDto> updateReportDefinition({
    required String tenantId,
    required String reportDefinitionId,
    required Map<String, Object?> data,
  }) async {
    final response = await _apiClient.patch(
      '/api/v1/report-definitions/$reportDefinitionId',
      queryParameters: {'tenantId': tenantId},
      data: data,
    );

    return ReportDefinitionDto.fromJson(response.data as Map<String, Object?>);
  }

  Future<void> archiveReportDefinition({
    required String tenantId,
    required String reportDefinitionId,
  }) async {
    await _apiClient.delete(
      '/api/v1/report-definitions/$reportDefinitionId',
      queryParameters: {'tenantId': tenantId},
    );
  }
}
