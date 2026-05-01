import '../../domain/connection.dart';
import '../dto/connection_dto.dart';

extension ConnectionDtoMapper on ConnectionDto {
  Connection toDomain() {
    return Connection(
      id: id,
      tenantId: tenantId,
      name: name,
      type: type,
      baseUrl: baseUrl,
      authType: authType,
      hasCredentialReference: hasCredentialReference,
      allowedHeaders: allowedHeaders,
      metadata: sanitizeConnectionMetadata(metadata),
      status: status,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
