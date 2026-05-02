import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';

final connectionsConfigProvider = Provider<ConnectionsConfig>((ref) {
  return const ConnectionsConfig(
    adminKey: AppConfig.delfosAdminKey,
    tenantId: AppConfig.delfosTenantId,
    actorRole: AppConfig.delfosActorRole,
  );
});

class ConnectionsConfig {
  const ConnectionsConfig({
    required this.adminKey,
    required this.tenantId,
    required this.actorRole,
  });

  final String adminKey;
  final String tenantId;
  final String actorRole;

  bool get canReadConnections =>
      adminKey.trim().isNotEmpty && tenantId.trim().isNotEmpty;

  bool get canMutateConnections {
    final role = actorRole.trim().toLowerCase();
    return canReadConnections &&
        (role == 'owner' || role == 'admin' || role == 'operator');
  }

  bool get canMutateCredentialAssociation {
    return canMutateConnections;
  }

  String get credentialAssociationMessage {
    if (canMutateCredentialAssociation) {
      return 'Associação declarativa permitida pelo contrato atual de connections.';
    }

    return 'Associação declarativa exige DELFOS_ACTOR_ROLE=owner, admin ou operator.';
  }

  String get mutationMessage {
    if (canMutateConnections) {
      return 'Criação e edição usam contratos administrativos declarativos de connections.';
    }

    return 'Criação e edição exigem DELFOS_ACTOR_ROLE=owner, admin ou operator.';
  }

  String get missingMessage {
    final missing = <String>[
      if (adminKey.trim().isEmpty) 'DELFOS_ADMIN_KEY',
      if (tenantId.trim().isEmpty) 'DELFOS_TENANT_ID',
    ];

    if (missing.isEmpty) {
      return 'Configuração temporária pronta para consultar fontes.';
    }

    return 'Configure ${missing.join(' e ')} via --dart-define.';
  }
}
