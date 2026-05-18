import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_error.dart';
import '../../data_catalog/application/data_catalog_config_provider.dart';
import '../data/repositories/semantic_models_repository.dart';
import '../domain/semantic_model.dart';

/// Declarative list of semantic models for the active tenant.
final semanticModelsProvider = FutureProvider<List<SemanticModel>>((ref) {
  final config = ref.watch(dataCatalogConfigProvider);
  if (!config.canReadCatalog) {
    throw AppError(
      type: AppErrorType.configurationIncomplete,
      message: config.missingMessage,
    );
  }

  return ref
      .watch(semanticModelsRepositoryProvider)
      .fetchSemanticModels(tenantId: config.tenantId);
});
