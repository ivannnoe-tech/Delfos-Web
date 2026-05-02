import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';

final credentialsConfigProvider = Provider<CredentialsConfig>((ref) {
  return const CredentialsConfig(
    adminKey: AppConfig.delfosAdminKey,
    tenantId: AppConfig.delfosTenantId,
    actorRole: AppConfig.delfosActorRole,
  );
});

class CredentialsConfig {
  const CredentialsConfig({
    required this.adminKey,
    required this.tenantId,
    required this.actorRole,
  });

  final String adminKey;
  final String tenantId;
  final String actorRole;

  bool get canReadCredentials =>
      adminKey.trim().isNotEmpty && tenantId.trim().isNotEmpty;

  bool get canMutateSensitiveCredentials {
    final role = actorRole.trim();
    return role == 'owner' || role == 'admin';
  }

  String get missingMessage {
    final missing = <String>[
      if (adminKey.trim().isEmpty) 'DELFOS_ADMIN_KEY',
      if (tenantId.trim().isEmpty) 'DELFOS_TENANT_ID',
    ];

    if (missing.isEmpty) {
      return 'Configuração temporária pronta para consultar credenciais.';
    }

    return 'Configure ${missing.join(' e ')} via --dart-define.';
  }

  String get sensitiveMutationMessage {
    if (canMutateSensitiveCredentials) {
      return 'Role temporária permite operações sensíveis de credentials.';
    }

    return 'Criação, rotação e revogação exigem DELFOS_ACTOR_ROLE=owner ou admin.';
  }
}
