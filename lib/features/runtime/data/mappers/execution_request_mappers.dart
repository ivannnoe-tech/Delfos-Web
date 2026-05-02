import '../../../../core/security/sensitive_values.dart';
import '../../domain/execution_request.dart';
import '../dto/execution_request_dto.dart';

extension ExecutionRequestDtoMapper on ExecutionRequestDto {
  ExecutionRequest toDomain() {
    return ExecutionRequest(
      id: sanitizeDeclarativeText(id),
      tenantId: sanitizeDeclarativeText(tenantId),
      requestKey: sanitizeDeclarativeText(requestKey),
      kind: sanitizeDeclarativeText(kind),
      status: sanitizeDeclarativeText(status),
      mode: sanitizeDeclarativeText(mode),
      queryDefinitionId: _safeOptional(queryDefinitionId),
      dashboardDefinitionId: _safeOptional(dashboardDefinitionId),
      reportDefinitionId: _safeOptional(reportDefinitionId),
      connectionId: _safeOptional(connectionId),
      datasetId: _safeOptional(datasetId),
      requestedByActorId: _safeOptional(requestedByActorId),
      requestedByRole: _safeOptional(requestedByRole),
      reason: _safeOptional(reason),
      message: _safeOptional(message),
      metadata: sanitizeDeclarativeMetadata(metadata),
      createdAt: _safeOptional(createdAt),
      updatedAt: _safeOptional(updatedAt),
    );
  }
}

String? _safeOptional(String? value) {
  final normalized = value?.trim();
  if (normalized == null || normalized.isEmpty) {
    return null;
  }
  final sanitized = sanitizeDeclarativeText(normalized);
  return sanitized == sensitiveValuePlaceholder ? null : sanitized;
}
