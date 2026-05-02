import 'package:delfos_web/core/network/api_client.dart';
import 'package:delfos_web/features/runtime/data/clients/execution_requests_client.dart';
import 'package:delfos_web/features/runtime/data/repositories/execution_requests_repository.dart';
import 'package:delfos_web/features/runtime/domain/execution_request.dart';
import 'package:delfos_web/features/runtime/domain/execution_request_demo_execute.dart';
import 'package:delfos_web/features/runtime/domain/execution_request_event.dart';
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

  test('listExecutionRequestEvents calls timeline endpoint with eventType',
      () async {
    final apiClient = _FakeApiClient({'items': <Object?>[]});
    final client = ExecutionRequestsClient(apiClient);

    await client.listExecutionRequestEvents(
      tenantId: 'tenant-1',
      executionRequestId: 'exec-1',
      eventType: 'blocked',
    );

    expect(apiClient.path, '/api/v1/runtime/execution-requests/exec-1/events');
    expect(apiClient.queryParameters, {
      'tenantId': 'tenant-1',
      'eventType': 'blocked',
    });
  });

  test('createExecutionRequestEvent posts administrative event payload',
      () async {
    final apiClient = _FakeApiClient(_minimalExecutionRequestEventResponse());
    final client = ExecutionRequestsClient(apiClient);

    await client.createExecutionRequestEvent(
      executionRequestId: 'exec-1',
      data: {
        'tenantId': 'tenant-1',
        'eventType': 'note_added',
        'message': 'safe note',
      },
    );

    expect(apiClient.path, '/api/v1/runtime/execution-requests/exec-1/events');
    expect(apiClient.body, {
      'tenantId': 'tenant-1',
      'eventType': 'note_added',
      'message': 'safe note',
    });
  });

  test('dryRunExecutionRequest posts to readiness endpoint with tenant',
      () async {
    final apiClient = _FakeApiClient(_minimalDryRunResponse());
    final client = ExecutionRequestsClient(apiClient);

    await client.dryRunExecutionRequest(
      tenantId: 'tenant-1',
      executionRequestId: 'exec-1',
    );

    expect(
      apiClient.path,
      '/api/v1/runtime/execution-requests/exec-1/dry-run',
    );
    expect(apiClient.queryParameters, {'tenantId': 'tenant-1'});
    expect(apiClient.body, isNull);
  });

  test('demoExecuteExecutionRequest posts to demo endpoint without body',
      () async {
    final apiClient = _FakeApiClient(_minimalDemoExecuteResponse());
    final client = ExecutionRequestsClient(apiClient);

    await client.demoExecuteExecutionRequest(
      tenantId: 'tenant-1',
      executionRequestId: 'exec-1',
    );

    expect(
      apiClient.path,
      '/api/v1/runtime/execution-requests/exec-1/demo-execute',
    );
    expect(apiClient.queryParameters, {'tenantId': 'tenant-1'});
    expect(apiClient.body, isNull);
  });

  test('repository maps dry-run response', () async {
    final apiClient = _FakeApiClient(_minimalDryRunResponse());
    final repository = ExecutionRequestsRepository(
      ExecutionRequestsClient(apiClient),
    );

    final result = await repository.dryRunExecutionRequest(
      tenantId: 'tenant-1',
      executionRequestId: 'exec-1',
    );

    expect(result.executionRequestId, 'exec-1');
    expect(result.ready, isTrue);
    expect(result.mode, 'dry_run');
    expect(result.checks.single.code, 'query_definition_found');
  });

  test('repository maps demo execute response', () async {
    final apiClient = _FakeApiClient(_minimalDemoExecuteResponse());
    final repository = ExecutionRequestsRepository(
      ExecutionRequestsClient(apiClient),
    );

    final result = await repository.demoExecuteExecutionRequest(
      tenantId: 'tenant-1',
      executionRequestId: 'exec-1',
    );

    expect(result, isA<ExecutionRequestDemoExecuteResult>());
    expect(result.executionRequestId, 'exec-1');
    expect(result.status, 'completed_demo');
    expect(result.mode, 'demo');
    expect(result.demoResult?.query?.sampleMetrics.single.key, 'demo_total');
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

  test('repository sanitizes administrative event before sending', () async {
    final apiClient = _FakeApiClient(_minimalExecutionRequestEventResponse());
    final repository = ExecutionRequestsRepository(
      ExecutionRequestsClient(apiClient),
    );

    await repository.createExecutionRequestEvent(
      executionRequestId: 'exec-1',
      draft: const ExecutionRequestEventDraft(
        tenantId: 'tenant-1',
        eventType: 'status_changed',
        nextStatus: 'blocked',
        message: 'Blocked by policy.',
        reason: 'runtime_foundation_only',
        metadata: {
          'origin': 'admin_console',
          'clientSecret': 'real-secret-value',
        },
      ),
    );

    expect(apiClient.body, {
      'tenantId': 'tenant-1',
      'eventType': 'status_changed',
      'nextStatus': 'blocked',
      'message': 'Blocked by policy.',
      'reason': 'runtime_foundation_only',
      'metadata': {'origin': 'admin_console'},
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

Map<String, Object?> _minimalExecutionRequestEventResponse() => {
      'id': 'event-1',
      'tenantId': 'tenant-1',
      'executionRequestId': 'exec-1',
      'requestKey': 'exec_req_1',
      'eventType': 'note_added',
      'nextStatus': 'accepted',
      'message': 'safe note',
      'metadata': <String, Object?>{},
      'createdAt': '2026-05-02T12:00:00.000Z',
    };

Map<String, Object?> _minimalDryRunResponse() => {
      'executionRequestId': 'exec-1',
      'requestKey': 'exec_req_1',
      'kind': 'query',
      'recommendedStatus': 'accepted',
      'ready': true,
      'checks': [
        {
          'code': 'query_definition_found',
          'message': 'Query definition exists for this tenant.',
          'target': 'executionRequest.queryDefinitionId',
        },
      ],
      'warnings': <Object?>[],
      'blockers': <Object?>[],
      'mode': 'dry_run',
      'message':
          'Dry-run readiness checked declarative contracts only. No real runtime execution was started.',
      'reason': 'dry_run_readiness_checked',
    };

Map<String, Object?> _minimalDemoExecuteResponse() => {
      'executionRequestId': 'exec-1',
      'requestKey': 'exec_req_1',
      'kind': 'query',
      'status': 'completed_demo',
      'mode': 'demo',
      'generatedAt': '2026-05-02T12:00:00.000Z',
      'ready': true,
      'summary': 'Demo execution completed with fictitious data only.',
      'checksCount': 1,
      'warningsCount': 0,
      'blockersCount': 0,
      'demoResult': {
        'query': {
          'sampleRows': [
            {'period': 'Jan demo', 'total_demo_value': 125000},
          ],
          'sampleMetrics': [
            {'key': 'demo_total', 'label': 'Demo total', 'value': 125000},
          ],
        },
      },
      'message': 'Demo result generated.',
      'reason': 'demo_runtime_executor_foundation',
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
