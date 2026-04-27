import 'package:delfos_web/core/network/api_client.dart';
import 'package:delfos_web/features/data_catalog/data/clients/data_catalog_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fetchDatasets calls the foundation datasets endpoint', () async {
    final apiClient = _FakeApiClient({'items': <Object?>[]});
    final client = DataCatalogClient(apiClient);

    await client.fetchDatasets(tenantId: 'tenant-1');

    expect(apiClient.path, '/api/v1/datasets');
    expect(apiClient.queryParameters, {'tenantId': 'tenant-1'});
  });

  test('fetchQueryDefinitions calls the foundation query endpoint', () async {
    final apiClient = _FakeApiClient({'items': <Object?>[]});
    final client = DataCatalogClient(apiClient);

    await client.fetchQueryDefinitions(tenantId: 'tenant-1');

    expect(apiClient.path, '/api/v1/query-definitions');
    expect(apiClient.queryParameters, {'tenantId': 'tenant-1'});
  });

  test('fetchDashboardDefinitions calls the foundation dashboard endpoint',
      () async {
    final apiClient = _FakeApiClient({'items': <Object?>[]});
    final client = DataCatalogClient(apiClient);

    await client.fetchDashboardDefinitions(tenantId: 'tenant-1');

    expect(apiClient.path, '/api/v1/dashboard-definitions');
    expect(apiClient.queryParameters, {'tenantId': 'tenant-1'});
  });
}

class _FakeApiClient implements ApiClient {
  _FakeApiClient(this.data);

  final Object? data;
  String? path;
  Map<String, Object?>? queryParameters;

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
}
