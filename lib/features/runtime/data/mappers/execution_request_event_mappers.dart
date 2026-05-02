import '../../../../core/security/sensitive_values.dart';
import '../../domain/execution_request_event.dart';
import '../dto/execution_request_event_dto.dart';

extension ExecutionRequestEventDtoMapper on ExecutionRequestEventDto {
  ExecutionRequestEvent toDomain() {
    return ExecutionRequestEvent(
      id: sanitizeDeclarativeText(id),
      tenantId: sanitizeDeclarativeText(tenantId),
      executionRequestId: sanitizeDeclarativeText(executionRequestId),
      requestKey: sanitizeDeclarativeText(requestKey),
      eventType: sanitizeDeclarativeText(eventType),
      previousStatus: _safeOptional(previousStatus),
      nextStatus: _safeOptional(nextStatus),
      message: _safeOptional(message),
      reason: _safeOptional(reason),
      actorId: _safeOptional(actorId),
      actorRole: _safeOptional(actorRole),
      metadata: sanitizeDeclarativeMetadata(metadata),
      createdAt: sanitizeDeclarativeText(createdAt),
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
