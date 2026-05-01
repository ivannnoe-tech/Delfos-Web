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

  test('fetchQueryPreview posts to preview endpoint with tenantId', () async {
    final apiClient = _FakeApiClient(_minimalQueryPreviewResponse());
    final client = DataCatalogClient(apiClient);

    await client.fetchQueryPreview(
      tenantId: 'tenant-1',
      queryDefinitionId: 'qd-123',
    );

    expect(apiClient.path, '/api/v1/query-definitions/qd-123/preview');
    expect(apiClient.queryParameters, {'tenantId': 'tenant-1'});
  });

  test('fetchQueryPreview includes rowLimit in body when provided', () async {
    final apiClient = _FakeApiClient(_minimalQueryPreviewResponse());
    final client = DataCatalogClient(apiClient);

    await client.fetchQueryPreview(
      tenantId: 'tenant-1',
      queryDefinitionId: 'qd-123',
      rowLimit: 10,
    );

    expect(apiClient.body, {'rowLimit': 10});
  });

  test('fetchDashboardPreview posts to preview endpoint with tenantId',
      () async {
    final apiClient = _FakeApiClient(_minimalDashboardPreviewResponse());
    final client = DataCatalogClient(apiClient);

    await client.fetchDashboardPreview(
      tenantId: 'tenant-1',
      dashboardDefinitionId: 'dd-456',
    );

    expect(apiClient.path, '/api/v1/dashboard-definitions/dd-456/preview');
    expect(apiClient.queryParameters, {'tenantId': 'tenant-1'});
  });

  test('fetchDashboardPreview includes rowLimitPerWidget in body when provided',
      () async {
    final apiClient = _FakeApiClient(_minimalDashboardPreviewResponse());
    final client = DataCatalogClient(apiClient);

    await client.fetchDashboardPreview(
      tenantId: 'tenant-1',
      dashboardDefinitionId: 'dd-456',
      rowLimitPerWidget: 5,
    );

    expect(apiClient.body, {'rowLimitPerWidget': 5});
  });
}

Map<String, Object?> _minimalQueryPreviewResponse() => {
      'mode': 'demo',
      'queryDefinitionId': 'qd-123',
      'queryKey': 'test_query',
      'generatedAt': '2026-04-30T00:00:00.000Z',
      'columns': <Object?>[],
      'rows': <Object?>[],
      'meta': <String, Object?>{},
    };

Map<String, Object?> _minimalDashboardPreviewResponse() => {
      'mode': 'demo',
      'dashboardDefinitionId': 'dd-456',
      'dashboardKey': 'test_dashboard',
      'generatedAt': '2026-04-30T00:00:00.000Z',
      'widgets': <Object?>[],
      'meta': <String, Object?>{},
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
