import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_error.dart';
import '../../data_catalog/application/data_catalog_config_provider.dart';
import '../data/repositories/execution_requests_repository.dart';
import '../domain/execution_request.dart';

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
