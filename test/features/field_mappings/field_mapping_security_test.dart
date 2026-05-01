import 'package:delfos_web/features/field_mappings/data/dto/field_mapping_dto.dart';
import 'package:delfos_web/features/field_mappings/data/mappers/field_mapping_mappers.dart';
import 'package:delfos_web/features/field_mappings/domain/field_mapping.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('mapper keeps supported contract fields and safe timestamps', () {
    final mapping = FieldMappingDto.fromJson({
      'id': 'mapping-1',
      'tenantId': 'tenant-1',
      'connectionId': '662d4f6e7a1c2b00124f0201',
      'datasetKey': 'orders',
      'sourcePath': 'order.total',
      'targetField': 'totalAmount',
      'targetType': 'money',
      'required': true,
      'transform': 'string_to_number',
      'status': 'active',
      'createdAt': '2026-05-01T00:00:00.000Z',
      'updatedAt': '2026-05-01T00:00:00.000Z',
      'metadata': {'private': 'must-not-render'},
    }).toDomain();

    expect(mapping.datasetKey, 'orders');
    expect(mapping.safeSourcePath, 'order.total');
    expect(mapping.safeTargetField, 'totalAmount');
    expect(mapping.transform, 'string_to_number');
    expect(mapping.createdAt, '2026-05-01T00:00:00.000Z');
    expect(mapping.toString(), isNot(contains('must-not-render')));
  });

  test('sanitizer masks sensitive-looking source and target names', () {
    const mapping = FieldMapping(
      id: 'mapping-1',
      tenantId: 'tenant-1',
      datasetKey: 'customers',
      sourcePath: 'customer.password',
      targetField: 'apiKey',
      targetType: 'string',
      required: false,
      status: 'active',
    );

    expect(mapping.safeSourcePath, '[valor omitido]');
    expect(mapping.safeTargetField, '[valor omitido]');
    expect(mapping.toString(), isNot(contains('real-secret-value')));
  });

  test('mapper drops sensitive optional values and normalizes required fields',
      () {
    final mapping = FieldMappingDto.fromJson({
      'id': 'mapping-1',
      'tenantId': 'tenant-1',
      'connectionId': 'clientSecret',
      'datasetKey': 'authorization',
      'sourcePath': 'profile.email',
      'targetField': 'email',
      'targetType': 'string',
      'required': false,
      'transform': 'private_key',
      'status': 'active',
    }).toDomain();

    expect(mapping.connectionId, isNull);
    expect(mapping.datasetKey, 'unknown');
    expect(mapping.transform, isNull);
  });

  test('sensitive detector covers common secret names', () {
    expect(looksSensitiveMappingValue('apiKey'), isTrue);
    expect(looksSensitiveMappingValue('client_secret'), isTrue);
    expect(looksSensitiveMappingValue('authorization'), isTrue);
    expect(looksSensitiveMappingValue('order.total'), isFalse);
  });
}
