import '../../domain/credential.dart';
import '../dto/credential_dto.dart';

extension CredentialDtoMapper on CredentialDto {
  Credential toDomain() {
    return Credential(
      id: id,
      credentialRef: credentialRef,
      tenantId: tenantId,
      connectionId: connectionId,
      type: type,
      provider: _safeOptional(provider),
      name: name,
      status: status,
      maskedPreview: _safeMaskedPreview(maskedPreview),
      createdAt: createdAt,
      updatedAt: updatedAt,
      rotatedAt: rotatedAt,
      revokedAt: revokedAt,
      createdBy: createdBy,
      updatedBy: updatedBy,
    );
  }
}

String? _safeOptional(String? value) {
  final normalized = value?.trim();
  if (normalized == null || normalized.isEmpty) {
    return null;
  }
  if (isSensitiveCredentialKey(normalized)) {
    return null;
  }
  return normalized;
}

String? _safeMaskedPreview(String? value) {
  final normalized = value?.trim();
  if (normalized == null || normalized.isEmpty) {
    return null;
  }
  if (!normalized.contains('*')) {
    return null;
  }
  return normalized;
}
