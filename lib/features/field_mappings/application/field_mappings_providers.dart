import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_error.dart';
import '../data/repositories/field_mappings_repository.dart';
import '../domain/field_mapping.dart';
import 'field_mappings_config_provider.dart';

final fieldMappingsProvider = FutureProvider<List<FieldMapping>>((ref) {
  final config = ref.watch(fieldMappingsConfigProvider);
  if (!config.canReadFieldMappings) {
    throw AppError(
      type: AppErrorType.configurationIncomplete,
      message: config.missingMessage,
    );
  }

  return ref
      .watch(fieldMappingsRepositoryProvider)
      .fetchFieldMappings(tenantId: config.tenantId);
});
