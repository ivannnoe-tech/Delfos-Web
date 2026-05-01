import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';

final fieldMappingsConfigProvider = Provider<FieldMappingsConfig>((ref) {
  return const FieldMappingsConfig(
    adminKey: AppConfig.delfosAdminKey,
    tenantId: AppConfig.delfosTenantId,
    actorRole: AppConfig.delfosActorRole,
  );
});

final fieldMappingsMutationContractProvider = Provider<bool>((ref) {
  return true;
});

class FieldMappingsConfig {
  const FieldMappingsConfig({
    required this.adminKey,
    required this.tenantId,
    required this.actorRole,
  });

  final String adminKey;
  final String tenantId;
  final String actorRole;

  bool get canReadFieldMappings =>
      adminKey.trim().isNotEmpty && tenantId.trim().isNotEmpty;

  bool get canMutateFieldMappings {
    final role = actorRole.trim();
    return role == 'owner' || role == 'admin' || role == 'operator';
  }

  String get mutationMessage {
    if (canMutateFieldMappings) {
      return 'Criacao, edicao e desativacao usam contratos administrativos declarativos.';
    }

    return 'Criacao, edicao e desativacao exigem DELFOS_ACTOR_ROLE=owner, admin ou operator.';
  }

  String get missingMessage {
    final missing = <String>[
      if (adminKey.trim().isEmpty) 'DELFOS_ADMIN_KEY',
      if (tenantId.trim().isEmpty) 'DELFOS_TENANT_ID',
    ];

    if (missing.isEmpty) {
      return 'Configuracao temporaria pronta para consultar mapeamentos.';
    }

    return 'Configure ${missing.join(' e ')} via --dart-define.';
  }
}
