import 'package:delfos_web/core/network/api_client.dart';
import 'package:delfos_web/features/connections/data/clients/connections_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fetchConnections calls the foundation connections endpoint', () async {
    final apiClient = _FakeApiClient({'items': <Object?>[]});
    final client = ConnectionsClient(apiClient);

    await client.fetchConnections(tenantId: 'tenant-1');

    expect(apiClient.path, '/api/v1/connections');
    expect(apiClient.queryParameters, {'tenantId': 'tenant-1'});
  });

  test('createConnection posts declarative connection payload', () async {
    final apiClient = _FakeApiClient(_connectionResponse());
    final client = ConnectionsClient(apiClient);
    final body = {
      'tenantId': 'tenant-1',
      'name': 'ERP API',
      'type': 'customer_api',
      'baseUrl': 'https://erp.example.test',
      'authType': 'none',
      'status': 'draft',
    };

    await client.createConnection(body);

    expect(apiClient.path, '/api/v1/connections');
    expect(apiClient.body, body);
  });

  test('updateConnection patches tenant-scoped connection', () async {
    final apiClient = _FakeApiClient(_connectionResponse());
    final client = ConnectionsClient(apiClient);

    await client.updateConnection(
      tenantId: 'tenant-1',
      id: 'connection-1',
      body: {'status': 'inactive'},
    );

    expect(apiClient.path, '/api/v1/connections/connection-1');
    expect(apiClient.queryParameters, {'tenantId': 'tenant-1'});
    expect(apiClient.body, {'status': 'inactive'});
  });
}

Map<String, Object?> _connectionResponse() => {
      'id': 'connection-1',
      'tenantId': 'tenant-1',
      'name': 'ERP API',
      'type': 'customer_api',
      'baseUrl': 'https://erp.example.test',
      'authType': 'none',
      'hasCredentialReference': false,
      'allowedHeaders': <Object?>[],
      'metadata': <String, Object?>{},
      'status': 'draft',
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
