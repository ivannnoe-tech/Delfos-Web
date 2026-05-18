import '../../../../core/network/api_client.dart';
import '../../../data_catalog/data/dto/list_response_dto.dart';
import '../dto/semantic_model_dto.dart';

/// HTTP client for the declarative semantic-models endpoints.
class SemanticModelsClient {
  const SemanticModelsClient(this._apiClient);

  final ApiClient _apiClient;

  Future<ListResponseDto<SemanticModelDto>> fetchSemanticModels({
    required String tenantId,
  }) async {
    final response = await _apiClient.get(
      '/api/v1/semantic-models',
      queryParameters: {'tenantId': tenantId},
    );
    return ListResponseDto.fromJson(
      response.data,
      SemanticModelDto.fromJson,
    );
  }

  Future<SemanticModelDto> createSemanticModel({
    required Map<String, Object?> data,
  }) async {
    final response = await _apiClient.post(
      '/api/v1/semantic-models',
      data: data,
    );
    return SemanticModelDto.fromJson(response.data as Map<String, Object?>);
  }

  Future<SemanticModelDto> updateSemanticModel({
    required String tenantId,
    required String semanticModelId,
    required Map<String, Object?> data,
  }) async {
    final response = await _apiClient.patch(
      '/api/v1/semantic-models/$semanticModelId',
      queryParameters: {'tenantId': tenantId},
      data: data,
    );
    return SemanticModelDto.fromJson(response.data as Map<String, Object?>);
  }

  Future<void> archiveSemanticModel({
    required String tenantId,
    required String semanticModelId,
  }) async {
    await _apiClient.delete(
      '/api/v1/semantic-models/$semanticModelId',
      queryParameters: {'tenantId': tenantId},
    );
  }
}
