import 'package:delfos_web/core/network/api_client.dart';
import 'package:delfos_web/features/runtime/data/clients/execution_requests_client.dart';
import 'package:delfos_web/features/runtime/data/repositories/execution_requests_repository.dart';
import 'package:delfos_web/features/runtime/domain/execution_request.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fetchExecutionRequests calls runtime list endpoint', () async {
    final apiClient = _FakeApiClient({'items': <Object?>[]});
    final client = ExecutionRequestsClient(apiClient);

    await client.fetchExecutionRequests(tenantId: 'tenant-1');

    expect(apiClient.path, '/api/v1/runtime/execution-requests');
    expect(apiClient.queryParameters, {'tenantId': 'tenant-1'});
  });

  test('fetchExecutionRequestById calls runtime detail endpoint', () async {
    final apiClient = _FakeApiClient(_minimalExecutionRequestResponse());
    final client = ExecutionRequestsClient(apiClient);

    await client.fetchExecutionRequestById(
      tenantId: 'tenant-1',
      executionRequestId: 'exec-1',
    );

    expect(apiClient.path, '/api/v1/runtime/execution-requests/exec-1');
    expect(apiClient.queryParameters, {'tenantId': 'tenant-1'});
  });

  test('createExecutionRequest posts to runtime foundation endpoint', () async {
    final apiClient = _FakeApiClient(_minimalExecutionRequestResponse());
    final client = ExecutionRequestsClient(apiClient);

    await client.createExecutionRequest(
      data: {
        'tenantId': 'tenant-1',
        'kind': 'query',
        'mode': 'future_runtime',
        'queryDefinitionId': 'query-1',
      },
    );

    expect(apiClient.path, '/api/v1/runtime/execution-requests');
    expect(apiClient.body, {
      'tenantId': 'tenant-1',
      'kind': 'query',
      'mode': 'future_runtime',
      'queryDefinitionId': 'query-1',
    });
  });

  test('repository sanitizes metadata and omits sensitive fields', () async {
    final apiClient = _FakeApiClient(_minimalExecutionRequestResponse());
    final repository = ExecutionRequestsRepository(
      ExecutionRequestsClient(apiClient),
    );

    await repository.createExecutionRequest(
      const ExecutionRequestDraft(
        tenantId: 'tenant-1',
        kind: 'query',
        mode: 'future_runtime',
        queryDefinitionId: 'query-1',
        metadata: {
          'domain': 'sales',
          'password': 'secret',
          'nested': {'clientSecret': 'secret', 'format': 'number'},
        },
      ),
    );

    expect(apiClient.body, {
      'tenantId': 'tenant-1',
      'kind': 'query',
      'mode': 'future_runtime',
      'queryDefinitionId': 'query-1',
      'metadata': {
        'domain': 'sales',
        'nested': {'format': 'number'},
      },
    });
  });
}

Map<String, Object?> _minimalExecutionRequestResponse() => {
      'id': 'exec-1',
      'tenantId': 'tenant-1',
      'requestKey': 'exec_req_1',
      'kind': 'query',
      'status': 'accepted',
      'mode': 'future_runtime',
      'queryDefinitionId': 'query-1',
      'reason': 'runtime_foundation_only',
      'metadata': <String, Object?>{},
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
  }) {
    throw UnimplementedError();
  }

  @override
  Future<Response<Object?>> delete(
    String path, {
    Map<String, Object?>? queryParameters,
  }) {
    throw UnimplementedError();
  }
}
