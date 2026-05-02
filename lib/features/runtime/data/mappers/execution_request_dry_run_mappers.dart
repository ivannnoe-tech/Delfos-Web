import '../../../../core/security/sensitive_values.dart';
import '../../domain/execution_request_dry_run.dart';
import '../dto/execution_request_dry_run_dto.dart';

extension ExecutionRequestDryRunDtoMapper on ExecutionRequestDryRunDto {
  ExecutionRequestDryRunResult toDomain() {
    return ExecutionRequestDryRunResult(
      executionRequestId: _safeText(executionRequestId),
      requestKey: _safeText(requestKey),
      kind: _safeText(kind),
      recommendedStatus: _safeText(recommendedStatus),
      ready: ready,
      checks: checks.map((item) => item.toDomain()).toList(growable: false),
      warnings: warnings.map((item) => item.toDomain()).toList(growable: false),
      blockers: blockers.map((item) => item.toDomain()).toList(growable: false),
      mode: _safeText(mode),
      message: _safeText(message),
      reason: _safeText(reason),
    );
  }
}

extension ExecutionRequestReadinessItemDtoMapper
    on ExecutionRequestReadinessItemDto {
  ExecutionRequestReadinessItem toDomain() {
    return ExecutionRequestReadinessItem(
      code: _safeText(code),
      message: _safeText(message),
      target: _safeOptional(target),
    );
  }
}

String _safeText(String value) {
  final sanitized = sanitizeDeclarativeText(value);
  return sanitized == sensitiveValuePlaceholder ? '-' : sanitized;
}

String? _safeOptional(String? value) {
  final normalized = value?.trim();
  if (normalized == null || normalized.isEmpty) {
    return null;
  }
  final sanitized = sanitizeDeclarativeText(normalized);
  return sanitized == sensitiveValuePlaceholder ? null : sanitized;
}
