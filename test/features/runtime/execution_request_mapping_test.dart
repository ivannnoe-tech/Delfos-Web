import 'package:delfos_web/features/runtime/data/dto/execution_request_demo_execute_dto.dart';
import 'package:delfos_web/features/runtime/data/dto/execution_request_dry_run_dto.dart';
import 'package:delfos_web/features/runtime/data/dto/execution_request_dto.dart';
import 'package:delfos_web/features/runtime/data/dto/execution_request_event_dto.dart';
import 'package:delfos_web/features/runtime/data/mappers/execution_request_demo_execute_mappers.dart';
import 'package:delfos_web/features/runtime/data/mappers/execution_request_dry_run_mappers.dart';
import 'package:delfos_web/features/runtime/data/mappers/execution_request_event_mappers.dart';
import 'package:delfos_web/features/runtime/data/mappers/execution_request_mappers.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('maps execution request response without sensitive metadata', () {
    final request = ExecutionRequestDto.fromJson({
      'id': 'exec-1',
      'tenantId': 'tenant-1',
      'requestKey': 'exec_req_1',
      'kind': 'query',
      'status': 'accepted',
      'mode': 'future_runtime',
      'queryDefinitionId': 'query-1',
      'requestedByActorId': 'operator-1',
      'requestedByRole': 'operator',
      'reason': 'runtime_foundation_only',
      'message': 'Runtime foundation request accepted.',
      'metadata': {
        'domain': 'sales',
        'apiKey': 'secret',
        'nested': {'token': 'secret', 'format': 'currency'},
      },
    }).toDomain();

    expect(request.requestKey, 'exec_req_1');
    expect(request.kind, 'query');
    expect(request.status, 'accepted');
    expect(request.metadata, {
      'domain': 'sales',
      'nested': {'format': 'currency'},
    });
  });

  test('maps execution request event response without sensitive content', () {
    final event = ExecutionRequestEventDto.fromJson({
      'id': 'event-1',
      'tenantId': 'tenant-1',
      'executionRequestId': 'exec-1',
      'requestKey': 'exec_req_1',
      'eventType': 'blocked',
      'previousStatus': 'accepted',
      'nextStatus': 'blocked',
      'actorId': 'operator-1',
      'actorRole': 'operator',
      'message': 'Blocked by foundation policy.',
      'reason': 'runtime_foundation_only',
      'metadata': {
        'origin': 'admin_console',
        'password': 'real-secret-value',
        'nested': {'token': 'secret', 'domain': 'sales'},
      },
      'createdAt': '2026-05-02T12:00:00.000Z',
    }).toDomain();

    expect(event.eventType, 'blocked');
    expect(event.previousStatus, 'accepted');
    expect(event.nextStatus, 'blocked');
    expect(event.metadata, {
      'origin': 'admin_console',
      'nested': {'domain': 'sales'},
    });
  });

  test('maps dry-run response without sensitive readiness content', () {
    final result = ExecutionRequestDryRunDto.fromJson({
      'executionRequestId': 'exec-1',
      'requestKey': 'exec_req_1',
      'kind': 'query',
      'recommendedStatus': 'blocked',
      'ready': false,
      'checks': [
        {
          'code': 'query_definition_found',
          'message': 'Query definition exists for this tenant.',
          'target': 'executionRequest.queryDefinitionId',
        },
      ],
      'warnings': [
        {
          'code': 'token_warning',
          'message': 'apiKey leaked',
          'target': 'metadata.apiKey',
        },
      ],
      'blockers': [
        {
          'code': 'dataset_missing',
          'message': 'Dataset reference is missing.',
          'target': 'executionRequest.datasetId',
        },
      ],
      'mode': 'dry_run',
      'message': 'Dry-run readiness checked declarative contracts only.',
      'reason': 'dry_run_readiness_checked',
    }).toDomain();

    expect(result.executionRequestId, 'exec-1');
    expect(result.ready, isFalse);
    expect(result.recommendedStatus, 'blocked');
    expect(result.mode, 'dry_run');
    expect(result.checks.single.code, 'query_definition_found');
    expect(result.warnings.single.code, '-');
    expect(result.warnings.single.message, '-');
    expect(result.warnings.single.target, isNull);
    expect(result.blockers.single.message, 'Dataset reference is missing.');
  });

  test('maps completed demo execute response with sanitized query result', () {
    final result = ExecutionRequestDemoExecuteDto.fromJson({
      'executionRequestId': 'exec-1',
      'requestKey': 'exec_req_1',
      'kind': 'query',
      'status': 'completed_demo',
      'mode': 'demo',
      'generatedAt': '2026-05-02T12:00:00.000Z',
      'ready': true,
      'summary': 'Demo execution completed with fictitious data only.',
      'checksCount': 6,
      'warningsCount': 0,
      'blockersCount': 0,
      'demoResult': {
        'query': {
          'sampleRows': [
            {
              'period': 'Jan demo',
              'total_demo_value': 125000,
              'apiKey': 'real-secret-value',
            },
          ],
          'sampleMetrics': [
            {
              'key': 'demo_total_value',
              'label': 'Demo total value',
              'value': 257500,
              'unit': 'demo_currency',
            },
            {
              'key': 'token_metric',
              'label': 'real-secret-value',
              'value': 1,
            },
          ],
        },
      },
      'message': 'Demo runtime executor foundation generated a safe result.',
      'reason': 'demo_runtime_executor_foundation',
    }).toDomain();

    expect(result.status, 'completed_demo');
    expect(result.mode, 'demo');
    expect(result.ready, isTrue);
    expect(result.checksCount, 6);
    expect(result.demoResult?.query?.sampleRows.single, {
      'period': 'Jan demo',
      'total_demo_value': 125000,
    });
    expect(result.demoResult?.query?.sampleMetrics, hasLength(1));
    expect(
      result.demoResult?.query?.sampleMetrics.single.key,
      'demo_total_value',
    );
  });

  test('maps blocked demo execute response without demo result', () {
    final result = ExecutionRequestDemoExecuteDto.fromJson({
      'executionRequestId': 'exec-1',
      'requestKey': 'exec_req_1',
      'kind': 'report',
      'status': 'blocked',
      'mode': 'demo',
      'generatedAt': '2026-05-02T12:00:00.000Z',
      'ready': false,
      'summary': 'Demo execution blocked by declarative readiness.',
      'checksCount': 2,
      'warningsCount': 1,
      'blockersCount': 1,
      'message': 'Readiness blockers found.',
      'reason': 'demo_runtime_executor_foundation',
    }).toDomain();

    expect(result.status, 'blocked');
    expect(result.ready, isFalse);
    expect(result.demoResult, isNull);
  });

  test('maps dashboard and report demo results by kind', () {
    final dashboard = ExecutionRequestDemoExecuteDto.fromJson({
      'executionRequestId': 'exec-dashboard',
      'requestKey': 'exec_req_dashboard',
      'kind': 'dashboard',
      'status': 'completed_demo',
      'mode': 'demo',
      'generatedAt': '2026-05-02T12:00:00.000Z',
      'ready': true,
      'summary': 'Dashboard demo.',
      'checksCount': 1,
      'warningsCount': 0,
      'blockersCount': 0,
      'demoResult': {
        'dashboard': {
          'sampleWidgets': [
            {
              'widgetKey': 'demo_widget',
              'title': 'Demo widget',
              'type': 'metric_card',
              'status': 'ready',
              'sampleMetrics': [
                {'key': 'demo_total', 'label': 'Demo total', 'value': 1},
              ],
            },
          ],
        },
      },
      'message': 'Dashboard demo result.',
      'reason': 'demo_runtime_executor_foundation',
    }).toDomain();

    final report = ExecutionRequestDemoExecuteDto.fromJson({
      'executionRequestId': 'exec-report',
      'requestKey': 'exec_req_report',
      'kind': 'report',
      'status': 'completed_demo',
      'mode': 'demo',
      'generatedAt': '2026-05-02T12:00:00.000Z',
      'ready': true,
      'summary': 'Report demo.',
      'checksCount': 1,
      'warningsCount': 0,
      'blockersCount': 0,
      'demoResult': {
        'report': {
          'sampleReportBlocks': [
            {
              'blockKey': 'demo_summary',
              'title': 'Demo summary',
              'type': 'summary',
              'status': 'ready',
            },
          ],
          'exportPreview':
              'Export preview only. No PDF, Excel or CSV file was generated.',
        },
      },
      'message': 'Report demo result.',
      'reason': 'demo_runtime_executor_foundation',
    }).toDomain();

    expect(
      dashboard.demoResult?.dashboard?.sampleWidgets.single.widgetKey,
      'demo_widget',
    );
    expect(
      report.demoResult?.report?.sampleReportBlocks.single.blockKey,
      'demo_summary',
    );
    expect(
      report.demoResult?.report?.exportPreview,
      contains('No PDF, Excel or CSV file was generated.'),
    );
  });
}
