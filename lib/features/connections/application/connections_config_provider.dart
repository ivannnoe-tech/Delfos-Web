import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';

final connectionsConfigProvider = Provider<ConnectionsConfig>((ref) {
  return const ConnectionsConfig(
    adminKey: AppConfig.delfosAdminKey,
    tenantId: AppConfig.delfosTenantId,
  );
});

class ConnectionsConfig {
  const ConnectionsConfig({
    required this.adminKey,
    required this.tenantId,
  });

  final String adminKey;
  final String tenantId;

  bool get canReadConnections =>
      adminKey.trim().isNotEmpty && tenantId.trim().isNotEmpty;

  String get missingMessage {
    final missing = <String>[
      if (adminKey.trim().isEmpty) 'DELFOS_ADMIN_KEY',
      if (tenantId.trim().isEmpty) 'DELFOS_TENANT_ID',
    ];

    if (missing.isEmpty) {
      return 'Configuracao temporaria pronta para consultar fontes.';
    }

    return 'Configure ${missing.join(' e ')} via --dart-define.';
  }
}
