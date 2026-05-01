import '../../../../core/network/api_client.dart';
import '../../../data_catalog/data/dto/list_response_dto.dart';
import '../dto/connection_dto.dart';

class ConnectionsClient {
  const ConnectionsClient(this._apiClient);

  final ApiClient _apiClient;

  Future<ListResponseDto<ConnectionDto>> fetchConnections({
    required String tenantId,
  }) async {
    final response = await _apiClient.get(
      '/api/v1/connections',
      queryParameters: {'tenantId': tenantId},
    );

    return ListResponseDto.fromJson(response.data, ConnectionDto.fromJson);
  }

  Future<ConnectionDto> createConnection(Map<String, Object?> body) async {
    final response = await _apiClient.post(
      '/api/v1/connections',
      data: body,
    );

    return ConnectionDto.fromJson(response.data as Map<String, Object?>);
  }

  Future<ConnectionDto> updateConnection({
    required String tenantId,
    required String id,
    required Map<String, Object?> body,
  }) async {
    final response = await _apiClient.patch(
      '/api/v1/connections/$id',
      queryParameters: {'tenantId': tenantId},
      data: body,
    );

    return ConnectionDto.fromJson(response.data as Map<String, Object?>);
  }
}
