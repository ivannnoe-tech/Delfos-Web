class CredentialDto {
  const CredentialDto({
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

  factory CredentialDto.fromJson(Map<String, Object?> json) {
    return CredentialDto(
      id: _readString(json, 'id'),
      credentialRef: _readString(json, 'credentialRef'),
      tenantId: _readString(json, 'tenantId'),
      connectionId: _readOptionalString(json, 'connectionId'),
      type: _readString(json, 'type', fallback: 'unknown'),
      provider: _readOptionalString(json, 'provider'),
      name: _readString(json, 'name', fallback: 'Credencial sem nome'),
      status: _readString(json, 'status', fallback: 'unknown'),
      maskedPreview: _readOptionalString(json, 'maskedPreview'),
      createdAt: _readOptionalString(json, 'createdAt'),
      updatedAt: _readOptionalString(json, 'updatedAt'),
      rotatedAt: _readOptionalString(json, 'rotatedAt'),
      revokedAt: _readOptionalString(json, 'revokedAt'),
      createdBy: _readOptionalString(json, 'createdBy'),
      updatedBy: _readOptionalString(json, 'updatedBy'),
    );
  }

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
}

String _readString(
  Map<String, Object?> json,
  String key, {
  String fallback = '',
}) {
  final value = json[key];
  if (value is String && value.trim().isNotEmpty) {
    return value;
  }
  return fallback;
}

String? _readOptionalString(Map<String, Object?> json, String key) {
  final value = _readString(json, key);
  return value.isEmpty ? null : value;
}
