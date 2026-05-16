import 'package:delfos_web/features/api_status/data/dto/api_health_status_dto.dart';
import 'package:delfos_web/features/api_status/data/mappers/api_health_status_mapper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('maps a healthy status payload to domain status', () {
    const dto = ApiHealthStatusDto(status: 'ok');

    final status = dto.toDomain();

    expect(status.isHealthy, isTrue);
    expect(status.message, 'API disponível.');
  });

  test('maps an unhealthy status payload to domain status', () {
    const dto = ApiHealthStatusDto(status: 'down');

    final status = dto.toDomain();

    expect(status.isHealthy, isFalse);
    expect(status.message, 'API indisponível.');
  });

  test('maps the actual delfos-api /health payload shape', () {
    // Mirrors HealthResponseDto from delfos-api: { status, timestamp,
    // uptimeSeconds }. Only status is part of the consumed contract; the
    // extra fields are ignored without breaking the mapping.
    final dto = ApiHealthStatusDto.fromJson(<String, Object?>{
      'status': 'ok',
      'timestamp': '2026-05-15T12:00:00.000Z',
      'uptimeSeconds': 12.34,
    });

    final status = dto.toDomain();

    expect(status.isHealthy, isTrue);
    expect(status.message, 'API disponível.');
  });
}
