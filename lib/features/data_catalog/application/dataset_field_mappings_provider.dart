import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_error.dart';
import '../../field_mappings/data/repositories/field_mappings_repository.dart';
import '../../field_mappings/domain/field_mapping.dart';
import '../domain/dataset.dart';
import 'data_catalog_config_provider.dart';

final datasetFieldMappingsProvider =
    FutureProvider.family<List<FieldMapping>, Dataset>((ref, dataset) {
  final config = ref.watch(dataCatalogConfigProvider);
  if (!config.canReadCatalog) {
    throw AppError(
      type: AppErrorType.configurationIncomplete,
      message: config.missingMessage,
    );
  }

  return ref.watch(fieldMappingsRepositoryProvider).fetchFieldMappings(
        tenantId: config.tenantId,
        datasetKey: dataset.datasetKey,
      );
});
