import 'package:delfos_web/features/runtime/data/dto/execution_request_dto.dart';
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
}
