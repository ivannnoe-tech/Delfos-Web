import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_error.dart';
import '../../field_mappings/domain/field_mapping.dart';
import '../data/repositories/data_catalog_repository.dart';
import '../domain/dataset.dart';
import 'data_catalog_config_provider.dart';
import 'dataset_field_mappings_provider.dart';

final queryDefinitionReadinessProvider =
    FutureProvider.family<QueryDefinitionReadiness, String>((ref, datasetId) {
  final config = ref.watch(dataCatalogConfigProvider);
  if (!config.canReadCatalog) {
    throw AppError(
      type: AppErrorType.configurationIncomplete,
      message: config.missingMessage,
    );
  }

  final normalizedDatasetId = datasetId.trim();
  if (normalizedDatasetId.isEmpty) {
    return QueryDefinitionReadiness.withoutDatasetReference();
  }

  return _loadReadiness(
    ref,
    tenantId: config.tenantId,
    datasetId: normalizedDatasetId,
  );
});

Future<QueryDefinitionReadiness> _loadReadiness(
  Ref ref, {
  required String tenantId,
  required String datasetId,
}) async {
  final dataset =
      await ref.watch(dataCatalogRepositoryProvider).fetchDatasetById(
            tenantId: tenantId,
            datasetId: datasetId,
          );
  final mappings =
      await ref.watch(datasetFieldMappingsProvider(dataset).future);

  return QueryDefinitionReadiness(
    datasetId: datasetId,
    dataset: dataset,
    mappings: mappings,
  );
}

class QueryDefinitionReadiness {
  const QueryDefinitionReadiness({
    required this.datasetId,
    required this.dataset,
    required this.mappings,
  });

  factory QueryDefinitionReadiness.withoutDatasetReference() {
    return const QueryDefinitionReadiness(
      datasetId: '',
      dataset: null,
      mappings: [],
    );
  }

  final String datasetId;
  final Dataset? dataset;
  final List<FieldMapping> mappings;

  bool get hasDatasetReference => datasetId.trim().isNotEmpty;

  bool get hasResolvedDataset => dataset != null;

  int get activeMappingCount {
    return mappings.where((mapping) => mapping.status == 'active').length;
  }

  int get incompleteMappingCount {
    return mappings.length - activeMappingCount;
  }

  bool get hasMappings => mappings.isNotEmpty;

  bool get hasIncompleteMappings => incompleteMappingCount > 0;
}
