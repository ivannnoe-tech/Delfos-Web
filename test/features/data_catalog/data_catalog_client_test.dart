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

  test('fetchDatasetById calls the foundation dataset detail endpoint',
      () async {
    final apiClient = _FakeApiClient(_minimalDatasetResponse());
    final client = DataCatalogClient(apiClient);

    await client.fetchDatasetById(
      tenantId: 'tenant-1',
      datasetId: 'dataset-1',
    );

    expect(apiClient.path, '/api/v1/datasets/dataset-1');
    expect(apiClient.queryParameters, {'tenantId': 'tenant-1'});
  });

  test('fetchQueryDefinitions calls the foundation query endpoint', () async {
    final apiClient = _FakeApiClient({'items': <Object?>[]});
    final client = DataCatalogClient(apiClient);

    await client.fetchQueryDefinitions(tenantId: 'tenant-1');

    expect(apiClient.path, '/api/v1/query-definitions');
    expect(apiClient.queryParameters, {'tenantId': 'tenant-1'});
  });

  test('fetchQueryDefinitionById calls the foundation query detail endpoint',
      () async {
    final apiClient = _FakeApiClient(_minimalQueryDefinitionResponse());
    final client = DataCatalogClient(apiClient);

    await client.fetchQueryDefinitionById(
      tenantId: 'tenant-1',
      queryDefinitionId: 'query-1',
    );

    expect(apiClient.path, '/api/v1/query-definitions/query-1');
    expect(apiClient.queryParameters, {'tenantId': 'tenant-1'});
  });

  test('createQueryDefinition posts to foundation query endpoint', () async {
    final apiClient = _FakeApiClient(_minimalQueryDefinitionResponse());
    final client = DataCatalogClient(apiClient);

    await client.createQueryDefinition(
      data: {
        'tenantId': 'tenant-1',
        'datasetId': 'dataset-1',
        'queryKey': 'sales_overview',
        'name': 'Visao geral de vendas',
      },
    );

    expect(apiClient.path, '/api/v1/query-definitions');
    expect(apiClient.body, {
      'tenantId': 'tenant-1',
      'datasetId': 'dataset-1',
      'queryKey': 'sales_overview',
      'name': 'Visao geral de vendas',
    });
  });

  test('updateQueryDefinition patches foundation query endpoint', () async {
    final apiClient = _FakeApiClient(_minimalQueryDefinitionResponse());
    final client = DataCatalogClient(apiClient);

    await client.updateQueryDefinition(
      tenantId: 'tenant-1',
      queryDefinitionId: 'query-1',
      data: {'name': 'Query atualizada'},
    );

    expect(apiClient.path, '/api/v1/query-definitions/query-1');
    expect(apiClient.queryParameters, {'tenantId': 'tenant-1'});
    expect(apiClient.body, {'name': 'Query atualizada'});
  });

  test('archiveQueryDefinition deletes foundation query endpoint', () async {
    final apiClient = _FakeApiClient(_minimalQueryDefinitionResponse());
    final client = DataCatalogClient(apiClient);

    await client.archiveQueryDefinition(
      tenantId: 'tenant-1',
      queryDefinitionId: 'query-1',
    );

    expect(apiClient.path, '/api/v1/query-definitions/query-1');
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

  test('createDashboardDefinition posts to foundation dashboard endpoint',
      () async {
    final apiClient = _FakeApiClient(_minimalDashboardDefinitionResponse());
    final client = DataCatalogClient(apiClient);

    await client.createDashboardDefinition(
      data: {
        'tenantId': 'tenant-1',
        'dashboardKey': 'sales_dashboard',
        'name': 'Dashboard de vendas',
      },
    );

    expect(apiClient.path, '/api/v1/dashboard-definitions');
    expect(apiClient.body, {
      'tenantId': 'tenant-1',
      'dashboardKey': 'sales_dashboard',
      'name': 'Dashboard de vendas',
    });
  });

  test('updateDashboardDefinition patches foundation dashboard endpoint',
      () async {
    final apiClient = _FakeApiClient(_minimalDashboardDefinitionResponse());
    final client = DataCatalogClient(apiClient);

    await client.updateDashboardDefinition(
      tenantId: 'tenant-1',
      dashboardDefinitionId: 'dashboard-1',
      data: {'name': 'Dashboard atualizado'},
    );

    expect(apiClient.path, '/api/v1/dashboard-definitions/dashboard-1');
    expect(apiClient.queryParameters, {'tenantId': 'tenant-1'});
    expect(apiClient.body, {'name': 'Dashboard atualizado'});
  });

  test('archiveDashboardDefinition deletes foundation dashboard endpoint',
      () async {
    final apiClient = _FakeApiClient(_minimalDashboardDefinitionResponse());
    final client = DataCatalogClient(apiClient);

    await client.archiveDashboardDefinition(
      tenantId: 'tenant-1',
      dashboardDefinitionId: 'dashboard-1',
    );

    expect(apiClient.path, '/api/v1/dashboard-definitions/dashboard-1');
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

Map<String, Object?> _minimalDatasetResponse() => {
      'id': 'dataset-1',
      'tenantId': 'tenant-1',
      'datasetKey': 'sales_orders',
      'name': 'Pedidos de venda',
      'status': 'active',
      'sourceType': 'api',
      'refreshMode': 'manual',
      'schemaMode': 'declared',
      'fields': <Object?>[],
      'primaryKeyFields': <Object?>[],
      'tags': <Object?>[],
      'metadata': <String, Object?>{},
      'settings': <String, Object?>{},
    };

Map<String, Object?> _minimalQueryDefinitionResponse() => {
      'id': 'query-1',
      'tenantId': 'tenant-1',
      'datasetId': 'dataset-1',
      'queryKey': 'sales_overview',
      'name': 'Visao geral de vendas',
      'status': 'active',
      'type': 'metric',
      'metrics': <Object?>[],
      'dimensions': <Object?>[],
      'filters': <Object?>[],
      'sorts': <Object?>[],
      'allowedGranularities': <Object?>[],
      'tags': <Object?>[],
      'metadata': <String, Object?>{},
      'settings': <String, Object?>{},
    };

Map<String, Object?> _minimalDashboardDefinitionResponse() => {
      'id': 'dashboard-1',
      'tenantId': 'tenant-1',
      'dashboardKey': 'sales_dashboard',
      'name': 'Dashboard de vendas',
      'status': 'active',
      'visibility': 'tenant',
      'layout': <String, Object?>{'type': 'grid'},
      'sections': <Object?>[],
      'widgets': <Object?>[],
      'filters': <Object?>[],
      'tags': <Object?>[],
      'metadata': <String, Object?>{},
      'settings': <String, Object?>{},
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
