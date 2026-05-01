import '../../../../core/network/api_client.dart';
import '../../../data_catalog/data/dto/list_response_dto.dart';
import '../dto/credential_dto.dart';

class CredentialsClient {
  const CredentialsClient(this._apiClient);

  final ApiClient _apiClient;

  Future<ListResponseDto<CredentialDto>> fetchCredentials({
    required String tenantId,
  }) async {
    final response = await _apiClient.get(
      '/api/v1/credentials',
      queryParameters: {'tenantId': tenantId},
    );

    return ListResponseDto.fromJson(response.data, CredentialDto.fromJson);
  }

  Future<CredentialDto> fetchCredential({
    required String tenantId,
    required String id,
  }) async {
    final response = await _apiClient.get(
      '/api/v1/credentials/$id',
      queryParameters: {'tenantId': tenantId},
    );

    return CredentialDto.fromJson(response.data as Map<String, Object?>);
  }

  Future<CredentialDto> createCredential(Map<String, Object?> body) async {
    final response = await _apiClient.post(
      '/api/v1/credentials',
      data: body,
    );

    return CredentialDto.fromJson(response.data as Map<String, Object?>);
  }

  Future<CredentialDto> rotateCredential({
    required String tenantId,
    required String id,
    required Map<String, Object?> body,
  }) async {
    final response = await _apiClient.patch(
      '/api/v1/credentials/$id/rotate',
      queryParameters: {'tenantId': tenantId},
      data: body,
    );

    return CredentialDto.fromJson(response.data as Map<String, Object?>);
  }

  Future<CredentialDto> revokeCredential({
    required String tenantId,
    required String id,
  }) async {
    final response = await _apiClient.patch(
      '/api/v1/credentials/$id/revoke',
      queryParameters: {'tenantId': tenantId},
    );

    return CredentialDto.fromJson(response.data as Map<String, Object?>);
  }
}
