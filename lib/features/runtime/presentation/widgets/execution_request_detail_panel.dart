import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_error.dart';
import '../../../../core/security/sensitive_values.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../../data_catalog/domain/dashboard_definition.dart';
import '../../../data_catalog/domain/query_definition.dart';
import '../../../report_definitions/domain/report_definition.dart';
import '../../application/runtime_providers.dart';
import '../../domain/execution_request.dart';
import 'execution_request_demo_execute_result.dart';
import 'execution_request_dry_run_result.dart';
import 'execution_request_events_timeline.dart';
import 'execution_request_foundation_notice.dart';
import 'execution_request_runtime_copy.dart';
import 'execution_request_status_badges.dart';

class ExecutionRequestDetailLoader extends ConsumerWidget {
  const ExecutionRequestDetailLoader({
    required this.requestId,
    required this.fallback,
    required this.queries,
    required this.dashboards,
    required this.reports,
    required this.mutationMessage,
    super.key,
  });

  final String requestId;
  final ExecutionRequest fallback;
  final List<QueryDefinition> queries;
  final List<DashboardDefinition> dashboards;
  final List<ReportDefinition> reports;
  final String mutationMessage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(executionRequestDetailProvider(requestId));
    return detail.when(
      loading: () => ExecutionRequestDetailPanel(
        request: fallback,
        queries: queries,
        dashboards: dashboards,
        reports: reports,
        mutationMessage: mutationMessage,
        loadingDetail: true,
      ),
      error: (error, stackTrace) => ExecutionRequestDetailPanel(
        request: fallback,
        queries: queries,
        dashboards: dashboards,
        reports: reports,
        mutationMessage: _safeErrorMessage(error),
      ),
      data: (request) => ExecutionRequestDetailPanel(
        request: request,
        queries: queries,
        dashboards: dashboards,
        reports: reports,
        mutationMessage: mutationMessage,
      ),
    );
  }
}

class ExecutionRequestDetailPanel extends StatelessWidget {
  const ExecutionRequestDetailPanel({
    required this.request,
    required this.queries,
    required this.dashboards,
    required this.reports,
    required this.mutationMessage,
    this.loadingDetail = false,
    super.key,
  });

  final ExecutionRequest request;
  final List<QueryDefinition> queries;
  final List<DashboardDefinition> dashboards;
  final List<ReportDefinition> reports;
  final String mutationMessage;
  final bool loadingDetail;

  @override
  Widget build(BuildContext context) {
    final query = _findQuery(request.queryDefinitionId);
    final dashboard = _findDashboard(request.dashboardDefinitionId);
    final report = _findReport(request.reportDefinitionId);

    return CatalogDetailPanel(
      title: request.requestKey.isEmpty ? request.id : request.requestKey,
      subtitle: request.id,
      keyMono: request.id,
      leadingIcon: executionRequestStatusIcon(request.status),
      leadingTone: executionRequestStatusTone(request.status),
      badges: executionRequestBadges(request),
      sections: [
        CatalogDetailSection(
          title: 'Resumo',
          children: [
            const ExecutionRequestFoundationNotice(),
            if (loadingDetail) ...[
              const SizedBox(height: DelfosSpacing.sm),
              const LinearProgressIndicator(),
            ],
            const SizedBox(height: DelfosSpacing.sm),
            _RuntimeStatusOverview(request: request),
            const SizedBox(height: DelfosSpacing.sm),
            CatalogDetailRow(label: 'Tenant', value: request.tenantId),
            CatalogDetailRow(
              label: 'Tipo',
              value:
                  '${executionRequestKindLabel(request.kind)} (${request.kind})',
            ),
            CatalogDetailRow(
              label: 'Status',
              value:
                  '${executionRequestStatusLabel(request.status)} (${request.status})',
            ),
            CatalogDetailRow(
              label: 'Modo',
              value:
                  '${executionRequestModeLabel(request.mode)} (${request.mode})',
            ),
            CatalogDetailRow(
              label: 'Reason',
              value: _safeOptionalDisplay(request.reason),
            ),
            CatalogDetailRow(
              label: 'Message',
              value: _safeOptionalDisplay(request.message),
            ),
            CatalogDetailRow(
              label: 'Actor',
              value: request.requestedByActorId,
              monospace: true,
            ),
            CatalogDetailRow(label: 'Role', value: request.requestedByRole),
            CatalogDetailRow(label: 'Criado em', value: request.createdAt),
            CatalogDetailRow(label: 'Atualizado em', value: request.updatedAt),
          ],
        ),
        CatalogDetailSection(
          title: 'Referências',
          children: [
            CatalogMetadataBlock(
              values: sanitizeDeclarativeMetadata({
                'queryDefinitionId': request.queryDefinitionId,
                'query': query == null ? 'Não resolvida' : query.name,
                'dashboardDefinitionId': request.dashboardDefinitionId,
                'dashboard':
                    dashboard == null ? 'Não resolvido' : dashboard.name,
                'reportDefinitionId': request.reportDefinitionId,
                'report': report == null ? 'Não resolvido' : report.name,
                'connectionId': request.connectionId,
                'datasetId': request.datasetId,
              }),
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Metadata sanitizada',
          children: [
            CatalogMetadataBlock(
              values: sanitizeDeclarativeMetadata(request.metadata),
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Eventos',
          children: [
            ExecutionRequestEventsTimeline(request: request),
          ],
        ),
        CatalogDetailSection(
          title: 'Dry-run',
          children: [
            ExecutionRequestDryRunSection(
              request: request,
              mutationMessage: mutationMessage,
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Execução demo',
          children: [
            ExecutionRequestDemoExecuteSection(
              request: request,
              mutationMessage: mutationMessage,
            ),
          ],
        ),
        CatalogDetailSection(
          title: 'Ações declarativas',
          children: [
            Text(
              mutationMessage,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ],
    );
  }

  QueryDefinition? _findQuery(String? id) {
    for (final query in queries) {
      if (query.id == id) {
        return query;
      }
    }
    return null;
  }

  DashboardDefinition? _findDashboard(String? id) {
    for (final dashboard in dashboards) {
      if (dashboard.id == id) {
        return dashboard;
      }
    }
    return null;
  }

  ReportDefinition? _findReport(String? id) {
    for (final report in reports) {
      if (report.id == id) {
        return report;
      }
    }
    return null;
  }
}

class _RuntimeStatusOverview extends StatelessWidget {
  const _RuntimeStatusOverview({required this.request});

  final ExecutionRequest request;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
      ),
      child: Padding(
        padding: const EdgeInsets.all(DelfosSpacing.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CatalogIconWrap(
              icon: executionRequestStatusIcon(request.status),
              tone: executionRequestStatusTone(request.status),
              size: 32,
            ),
            const SizedBox(width: DelfosSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    executionRequestStatusLabel(request.status),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: DelfosTypography.titleWeight,
                        ),
                  ),
                  const SizedBox(height: DelfosSpacing.xxs),
                  Text(
                    executionRequestStatusDescription(request.status),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: DelfosSpacing.xs),
                  CatalogBadge(
                    label: executionRequestModeDescription(request.mode),
                    tone: executionRequestModeTone(request.mode),
                    compact: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _safeErrorMessage(Object error) {
  final appError = error is AppError ? error : null;
  return [
    appError?.message ?? 'Não foi possível carregar o detalhe da solicitação.',
    if (appError?.requestId != null) 'Request ID: ${appError!.requestId}',
    if (appError?.correlationId != null)
      'Correlation ID: ${appError!.correlationId}',
  ].join('\n');
}

String? _safeOptionalDisplay(String? value) {
  final normalized = value?.trim();
  if (normalized == null || normalized.isEmpty) {
    return null;
  }
  final sanitized = sanitizeDeclarativeText(normalized);
  return sanitized == sensitiveValuePlaceholder ? '-' : sanitized;
}
