import 'package:delfos_web/core/network/api_client.dart';
import 'package:delfos_web/features/report_definitions/data/clients/report_definitions_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fetchReportDefinitions calls the foundation report endpoint', () async {
    final apiClient = _FakeApiClient({'items': <Object?>[]});
    final client = ReportDefinitionsClient(apiClient);

    await client.fetchReportDefinitions(tenantId: 'tenant-1');

    expect(apiClient.path, '/api/v1/report-definitions');
    expect(apiClient.queryParameters, {'tenantId': 'tenant-1'});
  });

  test('fetchReportDefinitionById calls the detail endpoint', () async {
    final apiClient = _FakeApiClient(_minimalReportDefinitionResponse());
    final client = ReportDefinitionsClient(apiClient);

    await client.fetchReportDefinitionById(
      tenantId: 'tenant-1',
      reportDefinitionId: 'report-1',
    );

    expect(apiClient.path, '/api/v1/report-definitions/report-1');
    expect(apiClient.queryParameters, {'tenantId': 'tenant-1'});
  });

  test('createReportDefinition posts to foundation report endpoint', () async {
    final apiClient = _FakeApiClient(_minimalReportDefinitionResponse());
    final client = ReportDefinitionsClient(apiClient);

    await client.createReportDefinition(
      data: {
        'tenantId': 'tenant-1',
        'reportKey': 'sales_report',
        'name': 'Relatorio de vendas',
      },
    );

    expect(apiClient.path, '/api/v1/report-definitions');
    expect(apiClient.body, {
      'tenantId': 'tenant-1',
      'reportKey': 'sales_report',
      'name': 'Relatorio de vendas',
    });
  });

  test('updateReportDefinition patches foundation report endpoint', () async {
    final apiClient = _FakeApiClient(_minimalReportDefinitionResponse());
    final client = ReportDefinitionsClient(apiClient);

    await client.updateReportDefinition(
      tenantId: 'tenant-1',
      reportDefinitionId: 'report-1',
      data: {'name': 'Relatorio atualizado'},
    );

    expect(apiClient.path, '/api/v1/report-definitions/report-1');
    expect(apiClient.queryParameters, {'tenantId': 'tenant-1'});
    expect(apiClient.body, {'name': 'Relatorio atualizado'});
  });

  test('archiveReportDefinition deletes foundation report endpoint', () async {
    final apiClient = _FakeApiClient(_minimalReportDefinitionResponse());
    final client = ReportDefinitionsClient(apiClient);

    await client.archiveReportDefinition(
      tenantId: 'tenant-1',
      reportDefinitionId: 'report-1',
    );

    expect(apiClient.path, '/api/v1/report-definitions/report-1');
    expect(apiClient.queryParameters, {'tenantId': 'tenant-1'});
  });
}

Map<String, Object?> _minimalReportDefinitionResponse() => {
      'id': 'report-1',
      'tenantId': 'tenant-1',
      'reportKey': 'sales_report',
      'name': 'Relatorio de vendas',
      'status': 'draft',
      'visibility': 'tenant',
      'layout': <String, Object?>{'type': 'paged'},
      'sections': <Object?>[],
      'blocks': <Object?>[],
      'filters': <Object?>[],
      'parameters': <Object?>[],
      'exportOptions': <String, Object?>{},
      'tags': <Object?>[],
      'metadata': <String, Object?>{},
      'settings': <String, Object?>{},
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
