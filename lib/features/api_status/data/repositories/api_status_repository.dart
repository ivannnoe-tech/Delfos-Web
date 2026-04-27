import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_error.dart';
import '../../domain/api_health_status.dart';
import '../clients/api_status_client.dart';
import '../mappers/api_health_status_mapper.dart';

final apiStatusClientProvider = Provider<ApiStatusClient>((ref) {
  return ApiStatusClient(ref.watch(apiClientProvider));
});

final apiStatusRepositoryProvider = Provider<ApiStatusRepository>((ref) {
  return ApiStatusRepository(ref.watch(apiStatusClientProvider));
});

class ApiStatusRepository {
  const ApiStatusRepository(this._client);

  final ApiStatusClient _client;

  Future<ApiHealthStatus> fetchHealth() async {
    try {
      final dto = await _client.fetchHealth();
      return dto.toDomain();
    } catch (error) {
      throw mapDioError(error);
    }
  }
}
