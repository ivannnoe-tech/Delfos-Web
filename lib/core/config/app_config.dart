class AppConfig {
  const AppConfig._();

  static const appName = 'Delfos Analytics';

  static const apiBaseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://localhost:3001',
  );

  static const apiHealthPath = String.fromEnvironment(
    'API_HEALTH_PATH',
    defaultValue: '/health',
  );

  static const delfosAdminKey = String.fromEnvironment('DELFOS_ADMIN_KEY');

  static const delfosTenantId = String.fromEnvironment('DELFOS_TENANT_ID');

  static const delfosActorId = String.fromEnvironment('DELFOS_ACTOR_ID');

  static const delfosActorRole = String.fromEnvironment('DELFOS_ACTOR_ROLE');

  static const apiTimeout = Duration(seconds: 20);

  static Map<String, String> foundationHeaders() {
    return const FoundationHeaderConfig(
      adminKey: delfosAdminKey,
      tenantId: delfosTenantId,
      actorId: delfosActorId,
      actorRole: delfosActorRole,
    ).toHeaders();
  }
}

class FoundationHeaderConfig {
  const FoundationHeaderConfig({
    required this.adminKey,
    required this.tenantId,
    required this.actorId,
    required this.actorRole,
  });

  final String adminKey;
  final String tenantId;
  final String actorId;
  final String actorRole;

  Map<String, String> toHeaders() {
    final headers = <String, String>{};

    void addIfConfigured(String name, String value) {
      final normalized = value.trim();
      if (normalized.isNotEmpty) {
        headers[name] = normalized;
      }
    }

    addIfConfigured('x-delfos-admin-key', adminKey);
    addIfConfigured('x-delfos-tenant-id', tenantId);
    addIfConfigured('x-delfos-actor-id', actorId);

    final role = actorRole.trim();
    if (_allowedFoundationRoles.contains(role)) {
      headers['x-delfos-actor-role'] = role;
    }

    return headers;
  }

  static const _allowedFoundationRoles = {
    'owner',
    'admin',
    'operator',
    'viewer',
  };
}
