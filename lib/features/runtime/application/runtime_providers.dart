import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_error.dart';
import '../../data_catalog/application/data_catalog_config_provider.dart';
import '../data/repositories/execution_requests_repository.dart';
import '../domain/execution_request.dart';
import '../domain/execution_request_event.dart';

final executionRequestsProvider = FutureProvider<List<ExecutionRequest>>((ref) {
  final config = ref.watch(dataCatalogConfigProvider);
  if (!config.canReadCatalog) {
    throw AppError(
      type: AppErrorType.configurationIncomplete,
      message: config.missingMessage,
    );
  }

  return ref
      .watch(executionRequestsRepositoryProvider)
      .fetchExecutionRequests(tenantId: config.tenantId);
});

final executionRequestDetailProvider =
    FutureProvider.family<ExecutionRequest, String>((ref, executionRequestId) {
  final config = ref.watch(dataCatalogConfigProvider);
  if (!config.canReadCatalog) {
    throw AppError(
      type: AppErrorType.configurationIncomplete,
      message: config.missingMessage,
    );
  }

  return ref
      .watch(executionRequestsRepositoryProvider)
      .fetchExecutionRequestById(
        tenantId: config.tenantId,
        executionRequestId: executionRequestId,
      );
});

final executionRequestEventsProvider = FutureProvider.family<
    List<ExecutionRequestEvent>, ExecutionRequestEventsQuery>((ref, query) {
  final config = ref.watch(dataCatalogConfigProvider);
  if (!config.canReadCatalog) {
    throw AppError(
      type: AppErrorType.configurationIncomplete,
      message: config.missingMessage,
    );
  }

  return ref
      .watch(executionRequestsRepositoryProvider)
      .listExecutionRequestEvents(
        tenantId: config.tenantId,
        executionRequestId: query.executionRequestId,
        eventType: query.eventType,
      );
});

class ExecutionRequestEventsQuery {
  const ExecutionRequestEventsQuery({
    required this.executionRequestId,
    this.eventType,
  });

  final String executionRequestId;
  final String? eventType;

  @override
  bool operator ==(Object other) {
    return other is ExecutionRequestEventsQuery &&
        other.executionRequestId == executionRequestId &&
        other.eventType == eventType;
  }

  @override
  int get hashCode => Object.hash(executionRequestId, eventType);
}
