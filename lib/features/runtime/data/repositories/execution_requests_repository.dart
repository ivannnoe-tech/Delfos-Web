import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_error.dart';
import '../../../../core/security/sensitive_values.dart';
import '../../domain/execution_request.dart';
import '../../domain/execution_request_demo_execute.dart';
import '../../domain/execution_request_dry_run.dart';
import '../../domain/execution_request_event.dart';
import '../clients/execution_requests_client.dart';
import '../mappers/execution_request_demo_execute_mappers.dart';
import '../mappers/execution_request_dry_run_mappers.dart';
import '../mappers/execution_request_event_mappers.dart';
import '../mappers/execution_request_mappers.dart';

final executionRequestsClientProvider =
    Provider<ExecutionRequestsClient>((ref) {
  return ExecutionRequestsClient(ref.watch(apiClientProvider));
});

final executionRequestsRepositoryProvider =
    Provider<ExecutionRequestsRepository>((ref) {
  return ExecutionRequestsRepository(
    ref.watch(executionRequestsClientProvider),
  );
});

class ExecutionRequestsRepository {
  const ExecutionRequestsRepository(this._client);

  final ExecutionRequestsClient _client;

  Future<List<ExecutionRequest>> fetchExecutionRequests({
    required String tenantId,
  }) async {
    try {
      final response = await _client.fetchExecutionRequests(tenantId: tenantId);
      return response.items
          .map((dto) => dto.toDomain())
          .toList(growable: false);
    } catch (error) {
      throw mapDioError(error);
    }
  }

  Future<ExecutionRequest> fetchExecutionRequestById({
    required String tenantId,
    required String executionRequestId,
  }) async {
    try {
      final dto = await _client.fetchExecutionRequestById(
        tenantId: tenantId,
        executionRequestId: executionRequestId,
      );
      return dto.toDomain();
    } catch (error) {
      throw mapDioError(error);
    }
  }

  Future<ExecutionRequest> createExecutionRequest(
    ExecutionRequestDraft draft,
  ) async {
    try {
      final dto = await _client.createExecutionRequest(
        data: _executionRequestDraftPayload(draft),
      );
      return dto.toDomain();
    } catch (error) {
      throw mapDioError(error);
    }
  }

  Future<List<ExecutionRequestEvent>> listExecutionRequestEvents({
    required String tenantId,
    required String executionRequestId,
    String? eventType,
  }) async {
    try {
      final response = await _client.listExecutionRequestEvents(
        tenantId: tenantId,
        executionRequestId: executionRequestId,
        eventType: eventType,
      );
      return response.items
          .map((dto) => dto.toDomain())
          .toList(growable: false);
    } catch (error) {
      throw mapDioError(error);
    }
  }

  Future<ExecutionRequestEvent> createExecutionRequestEvent({
    required String executionRequestId,
    required ExecutionRequestEventDraft draft,
  }) async {
    try {
      final dto = await _client.createExecutionRequestEvent(
        executionRequestId: executionRequestId,
        data: _executionRequestEventDraftPayload(draft),
      );
      return dto.toDomain();
    } catch (error) {
      throw mapDioError(error);
    }
  }

  Future<ExecutionRequestDryRunResult> dryRunExecutionRequest({
    required String tenantId,
    required String executionRequestId,
  }) async {
    try {
      final dto = await _client.dryRunExecutionRequest(
        tenantId: tenantId,
        executionRequestId: executionRequestId,
      );
      return dto.toDomain();
    } catch (error) {
      throw mapDioError(error);
    }
  }

  Future<ExecutionRequestDemoExecuteResult> demoExecuteExecutionRequest({
    required String tenantId,
    required String executionRequestId,
  }) async {
    try {
      final dto = await _client.demoExecuteExecutionRequest(
        tenantId: tenantId,
        executionRequestId: executionRequestId,
      );
      return dto.toDomain();
    } catch (error) {
      throw mapDioError(error);
    }
  }
}

Map<String, Object?> _executionRequestDraftPayload(
  ExecutionRequestDraft draft,
) {
  return _withoutEmptyValues({
    'tenantId': draft.tenantId.trim(),
    'kind': draft.kind.trim(),
    'mode': draft.mode.trim(),
    'queryDefinitionId': _safeOptionalText(draft.queryDefinitionId),
    'dashboardDefinitionId': _safeOptionalText(draft.dashboardDefinitionId),
    'reportDefinitionId': _safeOptionalText(draft.reportDefinitionId),
    'metadata': sanitizeDeclarativeMetadata(draft.metadata),
  });
}

Map<String, Object?> _withoutEmptyValues(Map<String, Object?> values) {
  final result = <String, Object?>{};
  for (final entry in values.entries) {
    final value = entry.value;
    if (value == null) {
      continue;
    }
    if (value is String && value.trim().isEmpty) {
      continue;
    }
    if (value is Iterable && value.isEmpty) {
      continue;
    }
    if (value is Map && value.isEmpty) {
      continue;
    }
    result[entry.key] = value;
  }
  return result;
}

String? _safeOptionalText(String? value) {
  final normalized = value?.trim();
  if (normalized == null || normalized.isEmpty) {
    return null;
  }

  final sanitized = sanitizeDeclarativeText(normalized);
  return sanitized == sensitiveValuePlaceholder ? null : sanitized;
}

Map<String, Object?> _executionRequestEventDraftPayload(
  ExecutionRequestEventDraft draft,
) {
  return _withoutEmptyValues({
    'tenantId': draft.tenantId.trim(),
    'eventType': draft.eventType.trim(),
    'nextStatus': _safeOptionalText(draft.nextStatus),
    'message': _safeOptionalText(draft.message),
    'reason': _safeOptionalText(draft.reason),
    'metadata': sanitizeDeclarativeMetadata(draft.metadata),
  });
}
