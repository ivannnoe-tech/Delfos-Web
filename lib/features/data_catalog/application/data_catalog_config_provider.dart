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

  bool get canMutateQueryDefinitions {
    final role = actorRole.trim().toLowerCase();
    return canReadCatalog &&
        (role == 'owner' || role == 'admin' || role == 'operator');
  }

  bool get canMutateDashboardDefinitions {
    final role = actorRole.trim().toLowerCase();
    return canReadCatalog &&
        (role == 'owner' || role == 'admin' || role == 'operator');
  }

  bool get canMutateReportDefinitions {
    final role = actorRole.trim().toLowerCase();
    return canReadCatalog &&
        (role == 'owner' || role == 'admin' || role == 'operator');
  }

  String get queryDefinitionMutationMessage {
    if (canMutateQueryDefinitions) {
      return 'Criacao, edicao e arquivamento usam contratos administrativos declarativos.';
    }

    return 'Criacao, edicao e arquivamento exigem DELFOS_ACTOR_ROLE=owner, admin ou operator.';
  }

  String get dashboardDefinitionMutationMessage {
    if (canMutateDashboardDefinitions) {
      return 'Criacao, edicao e arquivamento usam contratos administrativos declarativos de dashboard definitions.';
    }

    return 'Criacao, edicao e arquivamento exigem DELFOS_ACTOR_ROLE=owner, admin ou operator.';
  }

  String get reportDefinitionMutationMessage {
    if (canMutateReportDefinitions) {
      return 'Criacao, edicao e arquivamento usam contratos administrativos declarativos de report definitions.';
    }

    return 'Criacao, edicao e arquivamento exigem DELFOS_ACTOR_ROLE=owner, admin ou operator.';
  }

  String get missingMessage {
    final missing = <String>[
      if (adminKey.trim().isEmpty) 'DELFOS_ADMIN_KEY',
      if (tenantId.trim().isEmpty) 'DELFOS_TENANT_ID',
    ];

    if (missing.isEmpty) {
      return 'Configuração temporária pronta para consultas.';
    }

    return 'Configure ${missing.join(' e ')} via --dart-define.';
  }
}
