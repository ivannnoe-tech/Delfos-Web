import 'package:delfos_web/core/network/api_client.dart';
import 'package:delfos_web/features/field_mappings/data/clients/field_mappings_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fetchFieldMappings calls tenant-scoped field mappings endpoint',
      () async {
    final apiClient = _FakeApiClient({'items': <Object?>[]});
    final client = FieldMappingsClient(apiClient);

    await client.fetchFieldMappings(tenantId: 'tenant-1');

    expect(apiClient.path, '/api/v1/field-mappings');
    expect(apiClient.queryParameters, {'tenantId': 'tenant-1'});
  });

  test('fetchFieldMappings includes datasetKey filter when provided', () async {
    final apiClient = _FakeApiClient({'items': <Object?>[]});
    final client = FieldMappingsClient(apiClient);

    await client.fetchFieldMappings(
      tenantId: 'tenant-1',
      datasetKey: 'sales_orders',
    );

    expect(apiClient.path, '/api/v1/field-mappings');
    expect(apiClient.queryParameters, {
      'tenantId': 'tenant-1',
      'datasetKey': 'sales_orders',
    });
  });

  test('createFieldMapping posts declarative mapping payload', () async {
    final apiClient = _FakeApiClient(_fieldMappingResponse());
    final client = FieldMappingsClient(apiClient);
    final body = {
      'tenantId': 'tenant-1',
      'datasetKey': 'orders',
      'sourcePath': 'order.total',
      'targetField': 'totalAmount',
      'targetType': 'money',
      'required': true,
      'status': 'active',
    };

    await client.createFieldMapping(body);

    expect(apiClient.path, '/api/v1/field-mappings');
    expect(apiClient.body, body);
  });

  test('updateFieldMapping patches tenant-scoped mapping endpoint', () async {
    final apiClient = _FakeApiClient(_fieldMappingResponse());
    final client = FieldMappingsClient(apiClient);

    await client.updateFieldMapping(
      tenantId: 'tenant-1',
      id: 'mapping-1',
      body: {'status': 'inactive'},
    );

    expect(apiClient.path, '/api/v1/field-mappings/mapping-1');
    expect(apiClient.queryParameters, {'tenantId': 'tenant-1'});
    expect(apiClient.body, {'status': 'inactive'});
  });

  test('deactivateFieldMapping deletes tenant-scoped mapping endpoint',
      () async {
    final apiClient = _FakeApiClient(_fieldMappingResponse());
    final client = FieldMappingsClient(apiClient);

    await client.deactivateFieldMapping(tenantId: 'tenant-1', id: 'mapping-1');

    expect(apiClient.path, '/api/v1/field-mappings/mapping-1');
    expect(apiClient.queryParameters, {'tenantId': 'tenant-1'});
  });
}

Map<String, Object?> _fieldMappingResponse() => {
      'id': 'mapping-1',
      'tenantId': 'tenant-1',
      'datasetKey': 'orders',
      'sourcePath': 'order.total',
      'targetField': 'totalAmount',
      'targetType': 'money',
      'required': true,
      'status': 'active',
    };

class _FakeApiClient implements ApiClient {
  _FakeApiClient(this.data);

  final Object? data;
  String? path;
  Map<String, Object?>? queryParameters;
  Object? body;

  @override
  Future<Response<Object?>> get(
    String path, {
    Map<String, Object?>? queryParameters,
  }) async {
    this.path = path;
    this.queryParameters = queryParameters;

    return Response<Object?>(
      data: data,
      requestOptions: RequestOptions(path: path),
    );
  }

  @override
  Future<Response<Object?>> post(
    String path, {
    Object? data,
    Map<String, Object?>? queryParameters,
  }) async {
    this.path = path;
    this.queryParameters = queryParameters;
    body = data;

    return Response<Object?>(
      data: this.data,
      requestOptions: RequestOptions(path: path),
    );
  }

  @override
  Future<Response<Object?>> patch(
    String path, {
    Object? data,
    Map<String, Object?>? queryParameters,
  }) async {
    this.path = path;
    this.queryParameters = queryParameters;
    body = data;

    return Response<Object?>(
      data: this.data,
      requestOptions: RequestOptions(path: path),
    );
  }

  @override
  Future<Response<Object?>> delete(
    String path, {
    Map<String, Object?>? queryParameters,
  }) async {
    this.path = path;
    this.queryParameters = queryParameters;

    return Response<Object?>(
      data: data,
      requestOptions: RequestOptions(path: path),
    );
  }
}
