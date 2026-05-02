import 'package:delfos_web/features/runtime/data/dto/execution_request_dry_run_dto.dart';
import 'package:delfos_web/features/runtime/data/dto/execution_request_dto.dart';
import 'package:delfos_web/features/runtime/data/dto/execution_request_event_dto.dart';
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
}
