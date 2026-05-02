import '../../../../core/network/api_client.dart';
import '../../../data_catalog/data/dto/list_response_dto.dart';
import '../dto/field_mapping_dto.dart';

class FieldMappingsClient {
  const FieldMappingsClient(this._apiClient);

  final ApiClient _apiClient;

  Future<ListResponseDto<FieldMappingDto>> fetchFieldMappings({
    required String tenantId,
    String? datasetKey,
  }) async {
    final response = await _apiClient.get(
      '/api/v1/field-mappings',
      queryParameters: {
        'tenantId': tenantId,
        if (datasetKey != null && datasetKey.trim().isNotEmpty)
          'datasetKey': datasetKey.trim(),
      },
    );

    return ListResponseDto.fromJson(response.data, FieldMappingDto.fromJson);
  }

  Future<FieldMappingDto> createFieldMapping(
    Map<String, Object?> body,
  ) async {
    final response = await _apiClient.post(
      '/api/v1/field-mappings',
      data: body,
    );

    return FieldMappingDto.fromJson(response.data as Map<String, Object?>);
  }

  Future<FieldMappingDto> updateFieldMapping({
    required String tenantId,
    required String id,
    required Map<String, Object?> body,
  }) async {
    final response = await _apiClient.patch(
      '/api/v1/field-mappings/$id',
      queryParameters: {'tenantId': tenantId},
      data: body,
    );

    return FieldMappingDto.fromJson(response.data as Map<String, Object?>);
  }

  Future<FieldMappingDto> deactivateFieldMapping({
    required String tenantId,
    required String id,
  }) async {
    final response = await _apiClient.delete(
      '/api/v1/field-mappings/$id',
      queryParameters: {'tenantId': tenantId},
    );

    return FieldMappingDto.fromJson(response.data as Map<String, Object?>);
  }
}
