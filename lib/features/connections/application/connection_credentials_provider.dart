import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_error.dart';
import '../../credentials/data/repositories/credentials_repository.dart';
import '../../credentials/domain/credential.dart';
import 'connections_config_provider.dart';

final connectionCredentialAssociationContractProvider = Provider<bool>((ref) {
  return true;
});

final connectionCredentialsProvider = FutureProvider<List<Credential>>((ref) {
  final config = ref.watch(connectionsConfigProvider);
  if (!config.canReadConnections) {
    throw AppError(
      type: AppErrorType.configurationIncomplete,
      message: config.missingMessage,
    );
  }

  return ref
      .watch(credentialsRepositoryProvider)
      .fetchCredentials(tenantId: config.tenantId);
});

Credential? findCredentialForConnection({
  required List<Credential> credentials,
  required String connectionId,
}) {
  for (final credential in credentials) {
    if (credential.connectionId == connectionId) {
      return credential;
    }
  }

  return null;
}
