import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_error.dart';
import '../../../core/security/sensitive_values.dart';
import '../../../core/theme/tokens.dart';
import '../../../shared/widgets/delfos_widgets.dart';
import '../../data_catalog/application/data_catalog_config_provider.dart';
import '../../data_catalog/application/data_catalog_providers.dart';
import '../../data_catalog/domain/dashboard_definition.dart';
import '../../data_catalog/domain/query_definition.dart';
import '../../report_definitions/application/report_definitions_providers.dart';
import '../../report_definitions/domain/report_definition.dart';
import '../application/runtime_providers.dart';
import '../data/repositories/execution_requests_repository.dart';
import '../domain/execution_request.dart';
import 'widgets/execution_request_events_timeline.dart';

class ExecutionRequestsPage extends ConsumerStatefulWidget {
  const ExecutionRequestsPage({super.key});

  @override
  ConsumerState<ExecutionRequestsPage> createState() =>
      _ExecutionRequestsPageState();
}

class _ExecutionRequestsPageState extends ConsumerState<ExecutionRequestsPage> {
  final _searchController = TextEditingController();
  String _selectedKind = allFilterValue;
  String _selectedStatus = allFilterValue;
  String _selectedMode = allFilterValue;
  String? _selectedId;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(dataCatalogConfigProvider);
    final requests = ref.watch(executionRequestsProvider);

    if (!config.canReadCatalog) {
      return _StateScaffold(
        onRefresh: _refresh,
        child: DelfosConfigurationState(description: config.missingMessage),
      );
    }

    return requests.when(
      loading: () => _StateScaffold(
        onRefresh: _refresh,
        child: const DelfosLoadingState(
          message: 'Carregando solicitações de execução',
        ),
      ),
      error: (error, stackTrace) => _StateScaffold(
        onRefresh: _refresh,
        child: CatalogErrorView(error: error, onRetry: _refresh),
      ),
      data: (items) => _buildContent(items, config),
    );
  }

  Widget _buildContent(
    List<ExecutionRequest> items,
    DataCatalogConfig config,
  ) {
    final filtered = _filter(items);
    final implicitSelection =
        MediaQuery.sizeOf(context).width >= DelfosBreakpoints.mobile;
    final selected = _selectedRequest(
      filtered,
      implicitSelection: implicitSelection,
    );
    final queries = ref.watch(queryDefinitionsProvider).valueOrNull ?? const [];
    final dashboards =
        ref.watch(dashboardDefinitionsProvider).valueOrNull ?? const [];
    final reports =
        ref.watch(reportDefinitionsProvider).valueOrNull ?? const [];

    return CatalogPageScaffold(
      title: 'Execuções',
      description:
          'Runtime Monitor Foundation para solicitações declarativas de execução futura.',
      totalLabel: 'solicitações',
      totalValue: items.length,
      onRefresh: _refresh,
      stats: [
        CatalogStat(
          label: 'Accepted',
          value: '${items.where((item) => item.status == 'accepted').length}',
          description: 'foundation',
          icon: Icons.check_circle_outline,
          tone: CatalogBadgeTone.success,
        ),
        CatalogStat(
          label: 'Queries',
          value: '${items.where((item) => item.kind == 'query').length}',
          description: 'kind=query',
          icon: Icons.manage_search_outlined,
          tone: CatalogBadgeTone.primary,
        ),
        CatalogStat(
          label: 'Dashboards',
          value: '${items.where((item) => item.kind == 'dashboard').length}',
          description: 'kind=dashboard',
          icon: Icons.dashboard_customize_outlined,
          tone: CatalogBadgeTone.info,
        ),
        CatalogStat(
          label: 'Reports',
          value: '${items.where((item) => item.kind == 'report').length}',
          description: 'kind=report',
          icon: Icons.description_outlined,
          tone: CatalogBadgeTone.neutral,
        ),
      ],
      toolbar: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (config.canCreateExecutionRequests) ...[
            Align(
              alignment: Alignment.centerRight,
              child: DelfosButton(
                label: 'Nova solicitação',
                icon: Icons.add,
                onPressed: () => _createRequest(config),
              ),
            ),
            const SizedBox(height: DelfosSpacing.sm),
          ] else ...[
            Text(
              config.executionRequestMutationMessage,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: DelfosSpacing.sm),
          ],
          CatalogToolbar(
            searchController: _searchController,
            searchHint: 'Buscar por requestKey, id ou referência',
            onSearchChanged: (_) => setState(() {}),
            resultLabel: '${filtered.length} de ${items.length} resultados',
            filters: [
              CatalogFilterChips(
                label: 'Kind',
                selectedValue: _selectedKind,
                options: buildFilterOptions(
                  items.map((item) => item.kind),
                  allLabel: 'Todos',
                ),
                onSelected: (value) => setState(() => _selectedKind = value),
              ),
              CatalogFilterChips(
                label: 'Status',
                selectedValue: _selectedStatus,
                options: buildFilterOptions(
                  items.map((item) => item.status),
                  allLabel: 'Todos',
                ),
                onSelected: (value) => setState(() => _selectedStatus = value),
              ),
              CatalogFilterChips(
                label: 'Mode',
                selectedValue: _selectedMode,
                options: buildFilterOptions(
                  items.map((item) => item.mode),
                  allLabel: 'Todos',
                ),
                onSelected: (value) => setState(() => _selectedMode = value),
              ),
            ],
          ),
        ],
      ),
      content: CatalogTwoPaneLayout(
        list: CatalogEntityList(
          emptyTitle: items.isEmpty
              ? 'Nenhuma solicitação encontrada'
              : 'Nenhuma solicitação corresponde aos filtros',
          emptyDescription: items.isEmpty
              ? 'Registre solicitações declarativas para runtime futuro.'
              : 'Ajuste a busca ou remova filtros para ampliar os resultados.',
          children: [
            for (final request in filtered)
              CatalogEntityCard(
                title: request.requestKey.isEmpty
                    ? request.id
                    : request.requestKey,
                subtitle: request.id,
                description: _primaryReference(request),
                isSelected: selected?.id == request.id,
                onTap: () => setState(() => _selectedId = request.id),
                badges: [
                  CatalogBadge(
                    label: request.kind,
                    tone: _kindTone(request.kind),
                  ),
                  CatalogBadge(
                    label: request.status,
                    tone: _statusTone(request.status),
                  ),
                  CatalogBadge(
                    label: request.mode,
                    tone: typeTone(request.mode),
                  ),
                ],
                metrics: [
                  CatalogMetric(label: 'Kind', value: request.kind),
                  CatalogMetric(label: 'Status', value: request.status),
                  CatalogMetric(label: 'Mode', value: request.mode),
                ],
              ),
          ],
        ),
        detail: selected == null
            ? null
            : _ExecutionRequestDetailLoader(
                requestId: selected.id,
                fallback: selected,
                queries: queries.cast<QueryDefinition>(),
                dashboards: dashboards.cast<DashboardDefinition>(),
                reports: reports.cast<ReportDefinition>(),
                mutationMessage: config.executionRequestMutationMessage,
              ),
      ),
    );
  }

  List<ExecutionRequest> _filter(List<ExecutionRequest> items) {
    final query = _searchController.text.trim().toLowerCase();
    return items.where((item) {
      final haystack = [
        item.id,
        item.requestKey,
        item.kind,
        item.status,
        item.mode,
        item.queryDefinitionId,
        item.dashboardDefinitionId,
        item.reportDefinitionId,
        item.connectionId,
        item.datasetId,
      ].whereType<String>().join(' ').toLowerCase();
      final matchesSearch = query.isEmpty || haystack.contains(query);
      final matchesKind =
          _selectedKind == allFilterValue || item.kind == _selectedKind;
      final matchesStatus =
          _selectedStatus == allFilterValue || item.status == _selectedStatus;
      final matchesMode =
          _selectedMode == allFilterValue || item.mode == _selectedMode;
      return matchesSearch && matchesKind && matchesStatus && matchesMode;
    }).toList(growable: false);
  }

  ExecutionRequest? _selectedRequest(
    List<ExecutionRequest> items, {
    required bool implicitSelection,
  }) {
    if (items.isEmpty) {
      return null;
    }
    for (final item in items) {
      if (item.id == _selectedId) {
        return item;
      }
    }
    return implicitSelection ? items.first : null;
  }

  Future<void> _createRequest(DataCatalogConfig config) async {
    final references = await _loadReferences();
    if (references == null) {
      return;
    }
    if (!mounted) {
      return;
    }

    final result = await showDialog<_ExecutionRequestFormResult>(
      context: context,
      builder: (context) => _ExecutionRequestFormDialog(
        queries: references.queries,
        dashboards: references.dashboards,
        reports: references.reports,
      ),
    );
    if (result == null) {
      return;
    }

    await _runMutation(
      () async {
        final created = await ref
            .read(executionRequestsRepositoryProvider)
            .createExecutionRequest(result.toDraft(config.tenantId));
        if (mounted) {
          setState(() => _selectedId = created.id);
        }
        _refresh();
      },
      fallbackMessage: 'Não foi possível criar a solicitação de execução.',
    );
  }

  Future<_RuntimeReferences?> _loadReferences() async {
    try {
      final queries = await ref.read(queryDefinitionsProvider.future);
      final dashboards = await ref.read(dashboardDefinitionsProvider.future);
      final reports = await ref.read(reportDefinitionsProvider.future);
      return _RuntimeReferences(
        queries: queries,
        dashboards: dashboards,
        reports: reports,
      );
    } catch (error) {
      final appError = error is AppError ? error : null;
      final message = [
        appError?.message ??
            'Não foi possível carregar referências declarativas.',
        if (appError?.requestId != null) 'Request ID: ${appError!.requestId}',
        if (appError?.correlationId != null)
          'Correlation ID: ${appError!.correlationId}',
      ].join('\n');
      _showSafeMessage(message);
      return null;
    }
  }

  Future<void> _runMutation(
    Future<void> Function() mutation, {
    required String fallbackMessage,
  }) async {
    try {
      await mutation();
    } catch (error) {
      final appError = error is AppError ? error : null;
      final message = [
        appError?.message ?? fallbackMessage,
        if (appError?.requestId != null) 'Request ID: ${appError!.requestId}',
        if (appError?.correlationId != null)
          'Correlation ID: ${appError!.correlationId}',
      ].join('\n');
      _showSafeMessage(message);
    }
  }

  void _refresh() {
    ref.invalidate(executionRequestsProvider);
    if (_selectedId != null) {
      ref.invalidate(executionRequestDetailProvider(_selectedId!));
    }
    ref.invalidate(queryDefinitionsProvider);
    ref.invalidate(dashboardDefinitionsProvider);
    ref.invalidate(reportDefinitionsProvider);
  }

  void _showSafeMessage(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}

class _ExecutionRequestDetailLoader extends ConsumerWidget {
  const _ExecutionRequestDetailLoader({
    required this.requestId,
    required this.fallback,
    required this.queries,
    required this.dashboards,
    required this.reports,
    required this.mutationMessage,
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
      badges: [
        CatalogBadge(label: request.kind, tone: _kindTone(request.kind)),
        CatalogBadge(label: request.status, tone: _statusTone(request.status)),
        CatalogBadge(label: request.mode, tone: typeTone(request.mode)),
      ],
      sections: [
        CatalogDetailSection(
          title: 'Resumo',
          children: [
            const _RuntimeFoundationNotice(),
            if (loadingDetail) ...[
              const SizedBox(height: DelfosSpacing.sm),
              const LinearProgressIndicator(),
            ],
            const SizedBox(height: DelfosSpacing.sm),
            CatalogDetailRow(label: 'Tenant', value: request.tenantId),
            CatalogDetailRow(label: 'Kind', value: request.kind),
            CatalogDetailRow(label: 'Status', value: request.status),
            CatalogDetailRow(label: 'Mode', value: request.mode),
            CatalogDetailRow(label: 'Reason', value: request.reason),
            CatalogDetailRow(label: 'Message', value: request.message),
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

class _ExecutionRequestFormDialog extends StatefulWidget {
  const _ExecutionRequestFormDialog({
    required this.queries,
    required this.dashboards,
    required this.reports,
  });

  final List<QueryDefinition> queries;
  final List<DashboardDefinition> dashboards;
  final List<ReportDefinition> reports;

  @override
  State<_ExecutionRequestFormDialog> createState() =>
      _ExecutionRequestFormDialogState();
}

class _ExecutionRequestFormDialogState
    extends State<_ExecutionRequestFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _metadataController = TextEditingController();
  String _kind = 'query';
  String _mode = 'future_runtime';
  String? _queryDefinitionId;
  String? _dashboardDefinitionId;
  String? _reportDefinitionId;

  @override
  void dispose() {
    _metadataController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dialogWidth = math.min(
      760.0,
      math.max(280.0, MediaQuery.sizeOf(context).width - 48),
    );

    return AlertDialog(
      title: const Text('Nova solicitação declarativa'),
      content: SizedBox(
        width: dialogWidth,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _RuntimeFoundationNotice(),
                const SizedBox(height: DelfosSpacing.md),
                Wrap(
                  spacing: DelfosSpacing.md,
                  runSpacing: DelfosSpacing.sm,
                  children: [
                    SizedBox(
                      width: 220,
                      child: DropdownButtonFormField<String>(
                        initialValue: _kind,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'Kind'),
                        items: [
                          for (final kind in executionRequestKinds)
                            DropdownMenuItem(value: kind, child: Text(kind)),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _kind = value);
                          }
                        },
                      ),
                    ),
                    SizedBox(
                      width: 220,
                      child: DropdownButtonFormField<String>(
                        initialValue: _mode,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'Mode'),
                        items: [
                          for (final mode in executionRequestModes)
                            DropdownMenuItem(value: mode, child: Text(mode)),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _mode = value);
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: DelfosSpacing.sm),
                _ReferenceField(
                  label: 'Query definition obrigatória',
                  visible: _kind == 'query',
                  value: _queryDefinitionId,
                  items: [
                    for (final query in widget.queries)
                      _ReferenceOption(
                        value: query.id,
                        label: '${query.name} (${query.queryKey})',
                      ),
                  ],
                  onChanged: (value) => setState(() {
                    _queryDefinitionId = value;
                  }),
                ),
                _ReferenceField(
                  label: 'Dashboard definition obrigatória',
                  visible: _kind == 'dashboard',
                  value: _dashboardDefinitionId,
                  items: [
                    for (final dashboard in widget.dashboards)
                      _ReferenceOption(
                        value: dashboard.id,
                        label: '${dashboard.name} (${dashboard.dashboardKey})',
                      ),
                  ],
                  onChanged: (value) => setState(() {
                    _dashboardDefinitionId = value;
                  }),
                ),
                _ReferenceField(
                  label: 'Report definition obrigatória',
                  visible: _kind == 'report',
                  value: _reportDefinitionId,
                  items: [
                    for (final report in widget.reports)
                      _ReferenceOption(
                        value: report.id,
                        label: '${report.name} (${report.reportKey})',
                      ),
                  ],
                  onChanged: (value) => setState(() {
                    _reportDefinitionId = value;
                  }),
                ),
                const SizedBox(height: DelfosSpacing.sm),
                TextFormField(
                  controller: _metadataController,
                  decoration: const InputDecoration(
                    labelText: 'Metadata segura JSON opcional',
                    helperText:
                        'Objeto declarativo. Chaves sensíveis serão omitidas.',
                  ),
                  maxLines: 5,
                  validator: _validMetadata,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        DelfosButton(
          label: 'Cancelar',
          onPressed: () => Navigator.of(context).pop(),
          variant: DelfosButtonVariant.ghost,
        ),
        DelfosButton(
          label: 'Criar solicitação',
          icon: Icons.check,
          onPressed: _submit,
        ),
      ],
    );
  }

  String? _validMetadata(String? value) {
    try {
      _parseMetadata(value ?? '');
      return null;
    } catch (_) {
      return 'Informe um JSON object válido.';
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    Navigator.of(context).pop(
      _ExecutionRequestFormResult(
        kind: _kind,
        mode: _mode,
        queryDefinitionId: _kind == 'query' ? _queryDefinitionId : null,
        dashboardDefinitionId:
            _kind == 'dashboard' ? _dashboardDefinitionId : null,
        reportDefinitionId: _kind == 'report' ? _reportDefinitionId : null,
        metadata: _parseMetadata(_metadataController.text),
      ),
    );
  }
}

class _ReferenceField extends StatelessWidget {
  const _ReferenceField({
    required this.label,
    required this.visible,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final bool visible;
  final String? value;
  final List<_ReferenceOption> items;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    if (!visible) {
      return const SizedBox.shrink();
    }

    return DropdownButtonFormField<String>(
      initialValue: value ?? '',
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: [
        const DropdownMenuItem(
          value: '',
          child: Text('Selecione uma referência'),
        ),
        for (final item in items)
          DropdownMenuItem(value: item.value, child: Text(item.label)),
      ],
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Selecione a referência obrigatória para este kind.';
        }
        return null;
      },
      onChanged: (value) =>
          onChanged(value?.trim().isEmpty ?? true ? null : value),
    );
  }
}

class _RuntimeFoundationNotice extends StatelessWidget {
  const _RuntimeFoundationNotice();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.primaryContainer.withValues(alpha: 0.32),
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(DelfosSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Solicitação declarativa',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: DelfosTypography.titleWeight,
                  ),
            ),
            const SizedBox(height: DelfosSpacing.xs),
            Text(
              'Runtime real será fase futura. Nenhuma query será executada. Nenhum conector será chamado. Nenhum PDF/Excel/CSV será gerado.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExecutionRequestFormResult {
  const _ExecutionRequestFormResult({
    required this.kind,
    required this.mode,
    required this.metadata,
    this.queryDefinitionId,
    this.dashboardDefinitionId,
    this.reportDefinitionId,
  });

  final String kind;
  final String mode;
  final String? queryDefinitionId;
  final String? dashboardDefinitionId;
  final String? reportDefinitionId;
  final Map<String, Object?> metadata;

  ExecutionRequestDraft toDraft(String tenantId) {
    return ExecutionRequestDraft(
      tenantId: tenantId,
      kind: kind,
      mode: mode,
      queryDefinitionId: queryDefinitionId,
      dashboardDefinitionId: dashboardDefinitionId,
      reportDefinitionId: reportDefinitionId,
      metadata: metadata,
    );
  }
}

class _RuntimeReferences {
  const _RuntimeReferences({
    required this.queries,
    required this.dashboards,
    required this.reports,
  });

  final List<QueryDefinition> queries;
  final List<DashboardDefinition> dashboards;
  final List<ReportDefinition> reports;
}

class _ReferenceOption {
  const _ReferenceOption({required this.value, required this.label});

  final String value;
  final String label;
}

class _StateScaffold extends StatelessWidget {
  const _StateScaffold({
    required this.onRefresh,
    required this.child,
  });

  final VoidCallback onRefresh;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CatalogPageScaffold(
      title: 'Execuções',
      description:
          'Runtime Monitor Foundation para solicitações declarativas de execução futura.',
      totalLabel: 'solicitações',
      totalValue: 0,
      stats: const [],
      onRefresh: onRefresh,
      toolbar: const SizedBox.shrink(),
      content: SizedBox(height: 360, child: child),
    );
  }
}

Map<String, Object?> _parseMetadata(String value) {
  final normalized = value.trim();
  if (normalized.isEmpty) {
    return const {};
  }
  final decoded = jsonDecode(normalized);
  if (decoded is! Map) {
    throw const FormatException('JSON object esperado.');
  }
  return sanitizeDeclarativeMetadata(_normalizeMap(decoded));
}

Map<String, Object?> _normalizeMap(Map<Object?, Object?> values) {
  return {
    for (final entry in values.entries)
      entry.key.toString(): _normalizeValue(entry.value),
  };
}

Object? _normalizeValue(Object? value) {
  if (value is Map) {
    return _normalizeMap(value);
  }
  if (value is List) {
    return value.map(_normalizeValue).toList(growable: false);
  }
  return value;
}

String _primaryReference(ExecutionRequest request) {
  return request.queryDefinitionId ??
      request.dashboardDefinitionId ??
      request.reportDefinitionId ??
      request.datasetId ??
      'Referência não resolvida';
}

CatalogBadgeTone _kindTone(String kind) {
  return switch (kind) {
    'query' => CatalogBadgeTone.primary,
    'dashboard' => CatalogBadgeTone.info,
    'report' => CatalogBadgeTone.neutral,
    _ => CatalogBadgeTone.neutral,
  };
}

CatalogBadgeTone _statusTone(String status) {
  return switch (status) {
    'accepted' || 'completed_demo' => CatalogBadgeTone.success,
    'queued' => CatalogBadgeTone.info,
    'blocked' || 'not_supported' => CatalogBadgeTone.warning,
    'failed' => CatalogBadgeTone.danger,
    _ => CatalogBadgeTone.neutral,
  };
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
