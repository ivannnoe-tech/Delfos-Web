import '../../domain/api_health_status.dart';
import '../dto/api_health_status_dto.dart';

extension ApiHealthStatusMapper on ApiHealthStatusDto {
  ApiHealthStatus toDomain() {
    final normalizedStatus = status?.toLowerCase().trim();
    final isHealthy = normalizedStatus == null ||
        normalizedStatus == 'ok' ||
        normalizedStatus == 'healthy' ||
        normalizedStatus == 'up';

    return ApiHealthStatus(
      isHealthy: isHealthy,
      message: message ?? (isHealthy ? 'API disponível.' : 'API indisponível.'),
      service: service,
      version: version,
    );
  }
}
