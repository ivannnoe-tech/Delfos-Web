import 'package:delfos_web/core/error/app_error.dart';
import 'package:delfos_web/core/network/api_error.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses standardized API error contract', () {
    final error = parseApiError({
      'statusCode': 400,
      'error': 'Bad Request',
      'message': 'Validation failed',
      'details': [
        {'field': 'tenantId', 'message': 'tenantId must be a mongodb id'},
      ],
      'requestId': 'dev-req-001',
      'correlationId': 'dev-corr-001',
      'timestamp': '2026-04-26T12:00:00.000Z',
      'path': '/api/v1/datasets?tenantId=invalid',
      'method': 'GET',
    });

    expect(error.type, AppErrorType.validation);
    expect(
      error.message,
      'Alguns parâmetros enviados para a API são inválidos.',
    );
    expect(error.code, 'Bad Request');
    expect(error.statusCode, 400);
    expect(error.requestId, 'dev-req-001');
    expect(error.correlationId, 'dev-corr-001');
    expect(error.details, ['tenantId: tenantId must be a mongodb id']);
  });

  test('uses response headers when error body omits request identifiers', () {
    final error = parseApiError(
      {'statusCode': 401, 'error': 'Unauthorized'},
      requestIdHeader: 'req-header',
      correlationIdHeader: 'corr-header',
    );

    expect(error.type, AppErrorType.unauthenticated);
    expect(error.requestId, 'req-header');
    expect(error.correlationId, 'corr-header');
  });
}
