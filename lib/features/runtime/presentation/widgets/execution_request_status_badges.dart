import '../../../../shared/widgets/delfos_widgets.dart';
import '../../domain/execution_request.dart';
import 'execution_request_runtime_copy.dart';

List<CatalogBadge> executionRequestBadges(ExecutionRequest request) {
  return [
    CatalogBadge(
      label: '${executionRequestKindLabel(request.kind)} (${request.kind})',
      tone: executionRequestKindTone(request.kind),
    ),
    CatalogBadge(
      label:
          '${executionRequestStatusLabel(request.status)} (${request.status})',
      tone: executionRequestStatusTone(request.status),
    ),
    CatalogBadge(
      label: '${executionRequestModeLabel(request.mode)} (${request.mode})',
      tone: executionRequestModeTone(request.mode),
    ),
  ];
}

String primaryExecutionRequestReference(ExecutionRequest request) {
  return request.queryDefinitionId ??
      request.dashboardDefinitionId ??
      request.reportDefinitionId ??
      request.datasetId ??
      'Referência não resolvida';
}

CatalogBadgeTone executionRequestKindTone(String kind) {
  return switch (kind) {
    'query' => CatalogBadgeTone.primary,
    'dashboard' => CatalogBadgeTone.info,
    'report' => CatalogBadgeTone.neutral,
    _ => CatalogBadgeTone.neutral,
  };
}

CatalogBadgeTone executionRequestStatusTone(String status) {
  return switch (status) {
    'accepted' || 'completed_demo' => CatalogBadgeTone.success,
    'queued' => CatalogBadgeTone.info,
    'blocked' || 'not_supported' => CatalogBadgeTone.warning,
    'failed' => CatalogBadgeTone.danger,
    _ => CatalogBadgeTone.neutral,
  };
}

CatalogBadgeTone executionRequestModeTone(String mode) {
  return switch (mode) {
    'dry_run' => CatalogBadgeTone.info,
    'future_runtime' => CatalogBadgeTone.primary,
    'demo' => CatalogBadgeTone.neutral,
    _ => typeTone(mode),
  };
}
