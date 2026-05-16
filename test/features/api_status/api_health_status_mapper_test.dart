import 'package:delfos_web/features/api_status/data/dto/api_health_status_dto.dart';
import 'package:delfos_web/features/api_status/data/mappers/api_health_status_mapper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('maps healthy status payload to domain status', () {
    const dto = ApiHealthStatusDto(
      status: 'ok',
      message: 'ready',
      service: 'delfos-api',
      version: '0.1.0',
    );

    final status = dto.toDomain();

    expect(status.isHealthy, isTrue);
    expect(status.message, 'ready');
    expect(status.service, 'delfos-api');
    expect(status.version, '0.1.0');
  });

  test('maps unhealthy status payload to domain status', () {
    const dto = ApiHealthStatusDto(
      status: 'down',
    );

    final status = dto.toDomain();

    expect(status.isHealthy, isFalse);
    expect(status.message, 'API indisponível.');
  });

  test('maps the actual delfos-api /health payload shape', () {
    // Mirrors HealthResponseDto from delfos-api: { status, timestamp,
    // uptimeSeconds }. The API never sends message/service/version, so the
    // mapper must stay healthy and leave those fields null.
    final dto = ApiHealthStatusDto.fromJson(<String, Object?>{
      'status': 'ok',
      'timestamp': '2026-05-15T12:00:00.000Z',
      'uptimeSeconds': 12.34,
    });

    final status = dto.toDomain();

    expect(status.isHealthy, isTrue);
    expect(status.message, 'API disponível.');
    expect(status.service, isNull);
    expect(status.version, isNull);
  });
}
