import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';

final dataCatalogConfigProvider = Provider<DataCatalogConfig>((ref) {
  return const DataCatalogConfig(
    adminKey: AppConfig.delfosAdminKey,
    tenantId: AppConfig.delfosTenantId,
    actorId: AppConfig.delfosActorId,
    actorRole: AppConfig.delfosActorRole,
  );
});

class DataCatalogConfig {
  const DataCatalogConfig({
    required this.adminKey,
    required this.tenantId,
    required this.actorId,
    required this.actorRole,
  });

  final String adminKey;
  final String tenantId;
  final String actorId;
  final String actorRole;

  bool get canReadCatalog =>
      adminKey.trim().isNotEmpty && tenantId.trim().isNotEmpty;

  String get missingMessage {
    final missing = <String>[
      if (adminKey.trim().isEmpty) 'DELFOS_ADMIN_KEY',
      if (tenantId.trim().isEmpty) 'DELFOS_TENANT_ID',
    ];

    if (missing.isEmpty) {
      return 'Configuracao temporaria pronta para consultas.';
    }

    return 'Configure ${missing.join(' e ')} via --dart-define.';
  }
}
