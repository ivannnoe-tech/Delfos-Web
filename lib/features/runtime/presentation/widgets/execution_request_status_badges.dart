import 'package:flutter/material.dart';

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

IconData executionRequestKindIcon(String kind) {
  return switch (kind) {
    'query' => Icons.terminal_outlined,
    'dashboard' => Icons.space_dashboard_outlined,
    'report' => Icons.summarize_outlined,
    _ => Icons.link_outlined,
  };
}

/// Inline meta-line for the execution-request entity row, mirroring the
/// reference `.entity-row .meta-line`: declarative reference, actor/role and
/// mode. No secrets are rendered — only declarative identifiers and roles.
List<CatalogMetaItem> executionRequestMetaItems(ExecutionRequest request) {
  final actor = request.requestedByActorId?.trim();
  final role = request.requestedByRole?.trim();
  final actorLabel = [
    if (actor != null && actor.isNotEmpty) actor,
    if (role != null && role.isNotEmpty) role,
  ].join(' · ');

  return [
    CatalogMetaItem(
      label: primaryExecutionRequestReference(request),
      icon: executionRequestKindIcon(request.kind),
    ),
    if (actorLabel.isNotEmpty)
      CatalogMetaItem(label: actorLabel, icon: Icons.person_outline),
    CatalogMetaItem(
      label: executionRequestModeLabel(request.mode),
      icon: Icons.tune_outlined,
    ),
  ];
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
