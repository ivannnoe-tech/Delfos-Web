import '../../../../core/config/app_config.dart';
import '../../../../core/network/api_client.dart';
import '../dto/api_health_status_dto.dart';

class ApiStatusClient {
  const ApiStatusClient(this._apiClient);

  final ApiClient _apiClient;

  Future<ApiHealthStatusDto> fetchHealth() async {
    final response = await _apiClient.get(AppConfig.apiHealthPath);
    final data = response.data;

    if (data is Map) {
      final normalized = <String, Object?>{};
      for (final entry in data.entries) {
        normalized[entry.key.toString()] = entry.value;
      }

      return ApiHealthStatusDto.fromJson(normalized);
    }

    return const ApiHealthStatusDto(
      status: 'ok',
      message: 'API respondeu sem payload de status.',
    );
  }
}
