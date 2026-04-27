import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_error.dart';
import '../data/repositories/data_catalog_repository.dart';
import '../domain/dashboard_definition.dart';
import '../domain/dataset.dart';
import '../domain/query_definition.dart';
import 'data_catalog_config_provider.dart';

final datasetsProvider = FutureProvider<List<Dataset>>((ref) {
  final config = ref.watch(dataCatalogConfigProvider);
  if (!config.canReadCatalog) {
    throw AppError(
      type: AppErrorType.configurationIncomplete,
      message: config.missingMessage,
    );
  }

  return ref
      .watch(dataCatalogRepositoryProvider)
      .fetchDatasets(tenantId: config.tenantId);
});

final queryDefinitionsProvider = FutureProvider<List<QueryDefinition>>((ref) {
  final config = ref.watch(dataCatalogConfigProvider);
  if (!config.canReadCatalog) {
    throw AppError(
      type: AppErrorType.configurationIncomplete,
      message: config.missingMessage,
    );
  }

  return ref
      .watch(dataCatalogRepositoryProvider)
      .fetchQueryDefinitions(tenantId: config.tenantId);
});

final dashboardDefinitionsProvider =
    FutureProvider<List<DashboardDefinition>>((ref) {
  final config = ref.watch(dataCatalogConfigProvider);
  if (!config.canReadCatalog) {
    throw AppError(
      type: AppErrorType.configurationIncomplete,
      message: config.missingMessage,
    );
  }

  return ref
      .watch(dataCatalogRepositoryProvider)
      .fetchDashboardDefinitions(tenantId: config.tenantId);
});
