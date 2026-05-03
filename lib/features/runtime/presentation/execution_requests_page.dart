import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_error.dart';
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
import 'widgets/execution_request_create_dialog.dart';
import 'widgets/execution_request_detail_panel.dart';
import 'widgets/execution_request_runtime_copy.dart';
import 'widgets/execution_requests_filters.dart';
import 'widgets/execution_requests_list.dart';
import 'widgets/execution_requests_state_scaffold.dart';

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
      return ExecutionRequestsStateScaffold(
        onRefresh: _refresh,
        child: DelfosConfigurationState(description: config.missingMessage),
      );
    }

    return requests.when(
      loading: () => ExecutionRequestsStateScaffold(
        onRefresh: _refresh,
        child: const DelfosLoadingState(
          message: 'Carregando solicitações de execução',
        ),
      ),
      error: (error, stackTrace) => ExecutionRequestsStateScaffold(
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
    final references = RuntimeReferences(
      queries: (ref.watch(queryDefinitionsProvider).valueOrNull ?? const [])
          .cast<QueryDefinition>(),
      dashboards:
          (ref.watch(dashboardDefinitionsProvider).valueOrNull ?? const [])
              .cast<DashboardDefinition>(),
      reports: (ref.watch(reportDefinitionsProvider).valueOrNull ?? const [])
          .cast<ReportDefinition>(),
    );

    return CatalogPageScaffold(
      title: 'Execuções',
      description:
          'Runtime Monitor Foundation para solicitações declarativas de execução futura.',
      totalLabel: 'solicitações',
      totalValue: items.length,
      onRefresh: _refresh,
      stats: _stats(items),
      toolbar: ExecutionRequestsFilters(
        config: config,
        searchController: _searchController,
        items: items,
        filteredCount: filtered.length,
        selectedKind: _selectedKind,
        selectedStatus: _selectedStatus,
        selectedMode: _selectedMode,
        onSearchChanged: (_) => setState(() {}),
        onKindSelected: (value) => setState(() => _selectedKind = value),
        onStatusSelected: (value) => setState(() => _selectedStatus = value),
        onModeSelected: (value) => setState(() => _selectedMode = value),
        onCreatePressed: () => _createRequest(config),
      ),
      content: CatalogTwoPaneLayout(
        list: ExecutionRequestsList(
          items: items,
          filtered: filtered,
          selected: selected,
          onSelected: (id) => setState(() => _selectedId = id),
        ),
        detail: selected == null
            ? null
            : ExecutionRequestDetailLoader(
                requestId: selected.id,
                fallback: selected,
                queries: references.queries,
                dashboards: references.dashboards,
                reports: references.reports,
                mutationMessage: config.executionRequestMutationMessage,
              ),
      ),
    );
  }

  List<CatalogStat> _stats(List<ExecutionRequest> items) {
    return [
      CatalogStat(
        label: 'Aceitas',
        value: '${items.where((item) => item.status == 'accepted').length}',
        description: 'sem execucao real',
        icon: Icons.check_circle_outline,
        tone: CatalogBadgeTone.success,
      ),
      CatalogStat(
        label: 'Bloqueadas',
        value: '${items.where((item) => item.status == 'blocked').length}',
        description: 'blockers declarativos',
        icon: Icons.report_problem_outlined,
        tone: CatalogBadgeTone.warning,
      ),
      CatalogStat(
        label: 'Demo concluida',
        value:
            '${items.where((item) => item.status == 'completed_demo').length}',
        description: 'resultado ficticio',
        icon: Icons.task_alt_outlined,
        tone: CatalogBadgeTone.success,
      ),
      CatalogStat(
        label: 'Falhas',
        value: '${items.where((item) => item.status == 'failed').length}',
        description: executionRequestStatusLabel('failed'),
        icon: Icons.error_outline,
        tone: CatalogBadgeTone.danger,
      ),
    ];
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
    if (references == null || !mounted) {
      return;
    }

    final result = await showDialog<ExecutionRequestFormResult>(
      context: context,
      builder: (context) => ExecutionRequestCreateDialog(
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

  Future<RuntimeReferences?> _loadReferences() async {
    try {
      final queries = await ref.read(queryDefinitionsProvider.future);
      final dashboards = await ref.read(dashboardDefinitionsProvider.future);
      final reports = await ref.read(reportDefinitionsProvider.future);
      return RuntimeReferences(
        queries: queries,
        dashboards: dashboards,
        reports: reports,
      );
    } catch (error) {
      _showSafeMessage(
        _safeErrorMessage(
          error,
          fallback: 'Não foi possível carregar referências declarativas.',
        ),
      );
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
      _showSafeMessage(_safeErrorMessage(error, fallback: fallbackMessage));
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

String _safeErrorMessage(Object error, {required String fallback}) {
  final appError = error is AppError ? error : null;
  return [
    appError?.message ?? fallback,
    if (appError?.requestId != null) 'Request ID: ${appError!.requestId}',
    if (appError?.correlationId != null)
      'Correlation ID: ${appError!.correlationId}',
  ].join('\n');
}
