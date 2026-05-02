import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_error.dart';
import '../data/repositories/data_catalog_repository.dart';
import '../domain/dashboard_definition.dart';
import '../domain/dashboard_preview_result.dart';
import '../domain/dataset.dart';
import '../domain/query_definition.dart';
import '../domain/query_preview_result.dart';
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

final queryPreviewFamilyProvider =
    FutureProvider.family<QueryPreviewResult, String>((ref, queryDefinitionId) {
  final config = ref.watch(dataCatalogConfigProvider);
  if (!config.canReadCatalog) {
    throw AppError(
      type: AppErrorType.configurationIncomplete,
      message: config.missingMessage,
    );
  }

  return ref.watch(dataCatalogRepositoryProvider).previewQuery(
        tenantId: config.tenantId,
        queryDefinitionId: queryDefinitionId,
      );
});

final dashboardPreviewFamilyProvider =
    FutureProvider.family<DashboardPreviewResult, String>(
        (ref, dashboardDefinitionId) {
  final config = ref.watch(dataCatalogConfigProvider);
  if (!config.canReadCatalog) {
    throw AppError(
      type: AppErrorType.configurationIncomplete,
      message: config.missingMessage,
    );
  }

  return ref.watch(dataCatalogRepositoryProvider).previewDashboard(
        tenantId: config.tenantId,
        dashboardDefinitionId: dashboardDefinitionId,
      );
});
