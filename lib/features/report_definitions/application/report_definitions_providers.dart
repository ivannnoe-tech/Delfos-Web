import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_error.dart';
import '../../data_catalog/application/data_catalog_config_provider.dart';
import '../data/repositories/report_definitions_repository.dart';
import '../domain/report_definition.dart';

final reportDefinitionsProvider = FutureProvider<List<ReportDefinition>>((ref) {
  final config = ref.watch(dataCatalogConfigProvider);
  if (!config.canReadCatalog) {
    throw AppError(
      type: AppErrorType.configurationIncomplete,
      message: config.missingMessage,
    );
  }

  return ref
      .watch(reportDefinitionsRepositoryProvider)
      .fetchReportDefinitions(tenantId: config.tenantId);
});
