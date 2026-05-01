import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_error.dart';
import '../data/repositories/connections_repository.dart';
import '../domain/connection.dart';
import 'connections_config_provider.dart';

final connectionsProvider = FutureProvider<List<Connection>>((ref) {
  final config = ref.watch(connectionsConfigProvider);
  if (!config.canReadConnections) {
    throw AppError(
      type: AppErrorType.configurationIncomplete,
      message: config.missingMessage,
    );
  }

  return ref
      .watch(connectionsRepositoryProvider)
      .fetchConnections(tenantId: config.tenantId);
});
