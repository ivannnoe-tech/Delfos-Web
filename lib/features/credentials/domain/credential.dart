class Credential {
  const Credential({
    required this.id,
    required this.credentialRef,
    required this.tenantId,
    required this.type,
    required this.name,
    required this.status,
    this.connectionId,
    this.provider,
    this.maskedPreview,
    this.createdAt,
    this.updatedAt,
    this.rotatedAt,
    this.revokedAt,
    this.createdBy,
    this.updatedBy,
  });

  final String id;
  final String credentialRef;
  final String tenantId;
  final String? connectionId;
  final String type;
  final String? provider;
  final String name;
  final String status;
  final String? maskedPreview;
  final String? createdAt;
  final String? updatedAt;
  final String? rotatedAt;
  final String? revokedAt;
  final String? createdBy;
  final String? updatedBy;

  bool get hasProtectedSecret => credentialRef.trim().isNotEmpty;

  bool get canRevoke => status != 'revoked';

  String get shortId {
    if (id.length <= 10) {
      return id;
    }

    return '${id.substring(0, 6)}...${id.substring(id.length - 4)}';
  }

  String get safeProvider {
    final value = provider?.trim();
    return value == null || value.isEmpty ? type : value;
  }
}

class CredentialDraft {
  const CredentialDraft({
    required this.tenantId,
    required this.type,
    required this.name,
    required this.secretValue,
    this.connectionId,
    this.provider,
  });

  final String tenantId;
  final String? connectionId;
  final String type;
  final String? provider;
  final String name;
  final String secretValue;
}

class CredentialRotation {
  const CredentialRotation({
    required this.secretValue,
  });

  final String secretValue;
}

bool isSensitiveCredentialKey(String value) {
  final normalized = value.toLowerCase();
  return normalized.contains('secret') ||
      normalized.contains('token') ||
      normalized.contains('password') ||
      normalized.contains('passwd') ||
      normalized.contains('api_key') ||
      normalized.contains('apikey') ||
      normalized.contains('clientsecret') ||
      normalized.contains('client_secret') ||
      normalized.contains('private_key') ||
      normalized.contains('authorization') ||
      normalized.contains('credential') ||
      normalized.contains('connection_string') ||
      normalized.contains('connectionstring');
}
