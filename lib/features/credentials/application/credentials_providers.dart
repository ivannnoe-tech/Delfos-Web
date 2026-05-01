import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_error.dart';
import '../data/repositories/credentials_repository.dart';
import '../domain/credential.dart';
import 'credentials_config_provider.dart';

final credentialsProvider = FutureProvider<List<Credential>>((ref) {
  final config = ref.watch(credentialsConfigProvider);
  if (!config.canReadCredentials) {
    throw AppError(
      type: AppErrorType.configurationIncomplete,
      message: config.missingMessage,
    );
  }

  return ref
      .watch(credentialsRepositoryProvider)
      .fetchCredentials(tenantId: config.tenantId);
});

final credentialDetailProvider =
    FutureProvider.family<Credential, String>((ref, id) {
  final config = ref.watch(credentialsConfigProvider);
  if (!config.canReadCredentials) {
    throw AppError(
      type: AppErrorType.configurationIncomplete,
      message: config.missingMessage,
    );
  }

  return ref
      .watch(credentialsRepositoryProvider)
      .fetchCredential(tenantId: config.tenantId, id: id);
});
