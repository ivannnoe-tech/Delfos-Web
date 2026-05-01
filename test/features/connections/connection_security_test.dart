import 'package:delfos_web/features/connections/data/dto/connection_dto.dart';
import 'package:delfos_web/features/connections/data/mappers/connection_mappers.dart';
import 'package:delfos_web/features/connections/domain/connection.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('mapper drops sensitive metadata keys and values', () {
    final connection = ConnectionDto.fromJson({
      'id': 'connection-1',
      'tenantId': 'tenant-1',
      'name': 'ERP API',
      'type': 'customer_api',
      'baseUrl': 'https://user:pass@erp.example.test/path?api_key=super-secret',
      'authType': 'api_key_header',
      'hasCredentialReference': true,
      'allowedHeaders': ['x-client-id'],
      'metadata': {
        'provider': 'erp',
        'secret': 'super-secret',
        'description': 'Fonte declarativa',
      },
      'status': 'draft',
    }).toDomain();

    expect(connection.metadata.containsKey('secret'), isFalse);
    expect(connection.metadata.values, isNot(contains('super-secret')));
    expect(connection.safeBaseUrl, 'https://erp.example.test/path');
  });

  test('sanitizeConnectionMetadata keeps only scalar safe metadata', () {
    final metadata = sanitizeConnectionMetadata({
      'provider': 'erp',
      'nested': {'token': 'super-secret'},
      'tokenPreview': 'super-secret',
      'enabled': true,
    });

    expect(metadata, {'provider': 'erp', 'enabled': true});
  });
}
