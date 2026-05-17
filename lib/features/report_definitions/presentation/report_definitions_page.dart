import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_error.dart';
import '../../../core/theme/tokens.dart';
import '../../../shared/widgets/delfos_widgets.dart';
import '../../../shared/widgets/semantic/governance_status_badge.dart';
import '../../data_catalog/application/data_catalog_config_provider.dart';
import '../../data_catalog/application/data_catalog_providers.dart';
import '../../data_catalog/domain/dashboard_definition.dart';
import '../../data_catalog/domain/query_definition.dart';
import '../application/report_definitions_providers.dart';
import '../data/repositories/report_definitions_repository.dart';
import '../domain/report_definition.dart';
import 'widgets/report_definition_detail_panel.dart';
import 'widgets/report_definition_form_dialog.dart';
import 'widgets/report_definition_form_models.dart';

class ReportDefinitionsPage extends ConsumerStatefulWidget {
  const ReportDefinitionsPage({super.key});

  @override
  ConsumerState<ReportDefinitionsPage> createState() =>
      _ReportDefinitionsPageState();
}

class _ReportDefinitionsPageState extends ConsumerState<ReportDefinitionsPage> {
  final _searchController = TextEditingController();
  String _selectedStatus = allFilterValue;
  String _selectedVisibility = allFilterValue;
  GovernanceFilter _govFilter = GovernanceFilter.all;
  String? _selectedId;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(dataCatalogConfigProvider);
    final definitions = ref.watch(reportDefinitionsProvider);

    if (!config.canReadCatalog) {
      return _StateScaffold(
        onRefresh: () => ref.invalidate(reportDefinitionsProvider),
        child: DelfosConfigurationState(description: config.missingMessage),
      );
    }

    return definitions.when(
      loading: () => _StateScaffold(
        onRefresh: () => ref.invalidate(reportDefinitionsProvider),
        child: const CatalogListSkeleton(),
      ),
      error: (error, stackTrace) => _StateScaffold(
        onRefresh: () => ref.invalidate(reportDefinitionsProvider),
        child: CatalogErrorView(
          error: error,
          onRetry: () => ref.invalidate(reportDefinitionsProvider),
        ),
      ),
      data: (items) => _buildContent(items, config),
    );
  }

  Widget _buildContent(
    List<ReportDefinition> items,
    DataCatalogConfig config,
  ) {
    final queries = ref.watch(queryDefinitionsProvider).valueOrNull ?? const [];
    final dashboards =
        ref.watch(dashboardDefinitionsProvider).valueOrNull ?? const [];
    var filtered = _filter(items);

    // Apply governance filter
    if (_govFilter != GovernanceFilter.all) {
      filtered = filtered
          .where(
            (d) => CatalogGovernanceFilters.matchesFilter(
              _govFilter,
              d,
              getStatus: (d) => d.status,
              getDescription: (d) => d.description,
            ),
          )
          .toList();
    }

    final implicitSelection =
        MediaQuery.sizeOf(context).width >= DelfosBreakpoints.mobile;
    final selected = _selectedDefinition(
      filtered,
      implicitSelection: implicitSelection,
    );

    return CatalogPageScaffold(
      title: 'Definições de relatórios',
      description:
          'Report builder foundation para contratos administrativos declarativos.',
      totalLabel: 'relatórios',
      totalValue: items.length,
      onRefresh: _refresh,
      stats: [
        CatalogStat(
          label: 'Ativos',
          value: "${items.where((item) => item.status == 'active').length}",
          description: 'status active',
          icon: Icons.check_circle_outline,
          tone: CatalogBadgeTone.success,
        ),
        CatalogStat(
          label: 'Tenant',
          value: "${items.where((item) => item.visibility == 'tenant').length}",
          description: 'visibilidade',
          icon: Icons.business_outlined,
          tone: CatalogBadgeTone.primary,
        ),
        CatalogStat(
          label: 'Blocos',
          value: '${items.fold<int>(0, (sum, item) => sum + item.blockCount)}',
          description: 'estrutura',
          icon: Icons.view_quilt_outlined,
          tone: CatalogBadgeTone.info,
        ),
        CatalogStat(
          label: 'Export',
          value:
              '${items.where((item) => item.exportOptions.isNotEmpty).length}',
          description: 'declarativo',
          icon: Icons.file_download_outlined,
          tone: CatalogBadgeTone.neutral,
        ),
      ],
      toolbar: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (config.canMutateReportDefinitions) ...[
            Align(
              alignment: Alignment.centerRight,
              child: DelfosButton(
                label: 'Novo relatório',
                icon: Icons.add,
                onPressed: () => _createDefinition(config),
              ),
            ),
            const SizedBox(height: DelfosSpacing.sm),
          ],
          CatalogGovernanceFilters(
            selected: _govFilter,
            onChanged: (f) => setState(() => _govFilter = f),
            counts: CatalogGovernanceFilters.computeCounts(
              items: items,
              getStatus: (d) => d.status,
              getDescription: (d) => d.description,
              getTags: (d) => d.tags,
            ),
          ),
          const SizedBox(height: DelfosSpacing.xs),
          CatalogToolbar(
            searchController: _searchController,
            searchHint: 'Buscar por nome, chave ou tag',
            onSearchChanged: (_) => setState(() {}),
            resultLabel: '${filtered.length} de ${items.length} resultados',
            filters: [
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
                label: 'Visibilidade',
                selectedValue: _selectedVisibility,
                options: buildFilterOptions(
                  items.map((item) => item.visibility),
                  allLabel: 'Todas',
                ),
                onSelected: (value) =>
                    setState(() => _selectedVisibility = value),
              ),
            ],
          ),
        ],
      ),
      content: CatalogTwoPaneLayout(
        list: CatalogEntityList(
          isFiltered: items.isNotEmpty,
          onClearFilters: _clearFilters,
          emptyIcon: Icons.description_outlined,
          emptyActions: items.isEmpty && config.canMutateReportDefinitions
              ? [
                  PremiumStateAction(
                    label: 'Criar primeiro relatório',
                    icon: Icons.add,
                    onPressed: () => _createDefinition(config),
                  ),
                ]
              : const [],
          emptyFootnote: const PhaseSafeNotice(
            kind: PhaseNoticeKind.metadataOnly,
            compact: true,
          ),
          emptyTitle: items.isEmpty
              ? 'Nenhuma definição encontrada'
              : 'Nenhuma definição corresponde aos filtros',
          emptyDescription: items.isEmpty
              ? 'Crie report definitions declarativas para este tenant. '
                  'Exportação real é fase futura.'
              : 'Ajuste a busca ou remova filtros para ampliar os resultados.',
          children: [
            for (final definition in filtered)
              CatalogEntityCard(
                title: definition.name,
                subtitle: definition.reportKey,
                keyMono: definition.reportKey,
                description: definition.description,
                leadingIcon: Icons.description_outlined,
                leadingTone: typeTone(definition.visibility),
                isSelected: selected?.id == definition.id,
                onTap: () => setState(() => _selectedId = definition.id),
                badges: [
                  GovernanceStatusBadge(
                    status: definition.status,
                    compact: true,
                  ),
                  CatalogBadge(
                    label: definition.status,
                    tone: statusTone(definition.status),
                  ),
                  CatalogBadge(
                    label: definition.visibility,
                    tone: typeTone(definition.visibility),
                  ),
                ],
                metaItems: [
                  CatalogMetaItem(
                    label: '${definition.sectionCount} seções',
                    icon: Icons.view_agenda_outlined,
                  ),
                  CatalogMetaItem(
                    label: '${definition.blockCount} blocos',
                    icon: Icons.view_quilt_outlined,
                  ),
                  CatalogMetaItem(
                    label: '${definition.filterCount} filtros',
                    icon: Icons.filter_alt_outlined,
                  ),
                ],
                tags: safeCatalogTags(definition.tags),
              ),
          ],
        ),
        detail: selected == null
            ? null
            : ReportDefinitionDetailPanel(
                definition: selected,
                queries: queries.cast<QueryDefinition>(),
                dashboards: dashboards.cast<DashboardDefinition>(),
                canMutate: config.canMutateReportDefinitions,
                mutationMessage: config.reportDefinitionMutationMessage,
                onEdit: () => _editDefinition(selected),
                onArchive: () => _confirmArchive(selected),
              ),
      ),
    );
  }

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _selectedStatus = allFilterValue;
      _selectedVisibility = allFilterValue;
      _govFilter = GovernanceFilter.all;
    });
  }

  List<ReportDefinition> _filter(List<ReportDefinition> items) {
    return items.where((item) {
      final matchesSearch = matchesCatalogSearch(
        query: _searchController.text,
        name: item.name,
        key: item.reportKey,
        tags: item.tags,
      );
      final matchesStatus =
          _selectedStatus == allFilterValue || item.status == _selectedStatus;
      final matchesVisibility = _selectedVisibility == allFilterValue ||
          item.visibility == _selectedVisibility;

      return matchesSearch && matchesStatus && matchesVisibility;
    }).toList(growable: false);
  }

  ReportDefinition? _selectedDefinition(
    List<ReportDefinition> items, {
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

    if (!implicitSelection) {
      return null;
    }

    return items.first;
  }

  Future<void> _createDefinition(DataCatalogConfig config) async {
    final references = await _loadReferences();
    if (references == null) {
      return;
    }

    final result = await _showForm(
      title: 'Novo relatório declarativo',
      submitLabel: 'Criar relatório',
      queries: references.queries,
      dashboards: references.dashboards,
    );
    if (result == null) {
      return;
    }

    await _runMutation(
      () async {
        final created = await ref
            .read(reportDefinitionsRepositoryProvider)
            .createReportDefinition(result.toDraft(config.tenantId));
        if (mounted) {
          setState(() => _selectedId = created.id);
        }
        _refresh();
      },
      fallbackMessage: 'Não foi possível criar a report definition.',
    );
  }

  Future<void> _editDefinition(ReportDefinition definition) async {
    final references = await _loadReferences();
    if (references == null) {
      return;
    }

    final result = await _showForm(
      title: 'Editar relatório declarativo',
      submitLabel: 'Salvar relatório',
      queries: references.queries,
      dashboards: references.dashboards,
      initialDefinition: definition,
    );
    if (result == null) {
      return;
    }

    await _runMutation(
      () async {
        final updated = await ref
            .read(reportDefinitionsRepositoryProvider)
            .updateReportDefinition(
              tenantId: definition.tenantId,
              reportDefinitionId: definition.id,
              update: result.toUpdate(),
            );
        if (mounted) {
          setState(() => _selectedId = updated.id);
        }
        _refresh();
      },
      fallbackMessage: 'Não foi possível atualizar a report definition.',
    );
  }

  Future<void> _confirmArchive(ReportDefinition definition) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Arquivar report definition'),
        content: const Text(
          'A report definition será arquivada de forma declarativa. Nenhum '
          'PDF, Excel, CSV ou runtime real será gerado.',
        ),
        actions: [
          DelfosButton(
            label: 'Cancelar',
            onPressed: () => Navigator.of(context).pop(false),
            variant: DelfosButtonVariant.ghost,
          ),
          DelfosButton(
            label: 'Arquivar',
            icon: Icons.archive_outlined,
            onPressed: () => Navigator.of(context).pop(true),
            variant: DelfosButtonVariant.destructive,
          ),
        ],
      ),
    );

    if (confirmed != true) {
      return;
    }

    await _runMutation(
      () async {
        await ref
            .read(reportDefinitionsRepositoryProvider)
            .archiveReportDefinition(
              tenantId: definition.tenantId,
              reportDefinitionId: definition.id,
            );
        if (mounted) {
          setState(() => _selectedId = null);
        }
        _refresh();
      },
      fallbackMessage: 'Não foi possível arquivar a report definition.',
    );
  }

  Future<_ReportReferences?> _loadReferences() async {
    try {
      final queries = await ref.read(queryDefinitionsProvider.future);
      final dashboards = await ref.read(dashboardDefinitionsProvider.future);
      return _ReportReferences(
        queries: queries,
        dashboards: dashboards,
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

  Future<ReportDefinitionFormResult?> _showForm({
    required String title,
    required String submitLabel,
    required List<QueryDefinition> queries,
    required List<DashboardDefinition> dashboards,
    ReportDefinition? initialDefinition,
  }) {
    return showDialog<ReportDefinitionFormResult>(
      context: context,
      builder: (context) => ReportDefinitionFormDialog(
        title: title,
        submitLabel: submitLabel,
        queries: queries,
        dashboards: dashboards,
        initialDefinition: initialDefinition,
      ),
    );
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
    ref.invalidate(reportDefinitionsProvider);
    ref.invalidate(queryDefinitionsProvider);
    ref.invalidate(dashboardDefinitionsProvider);
  }

  void _showSafeMessage(String message) {
    if (!mounted) {
      return;
    }

    DelfosToast.showError(context, message: message);
  }
}

class _ReportReferences {
  const _ReportReferences({
    required this.queries,
    required this.dashboards,
  });

  final List<QueryDefinition> queries;
  final List<DashboardDefinition> dashboards;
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
      title: 'Definições de relatórios',
      description:
          'Report builder foundation para contratos administrativos declarativos.',
      totalLabel: 'relatórios',
      totalValue: 0,
      stats: const [],
      onRefresh: onRefresh,
      toolbar: const SizedBox.shrink(),
      content: child,
    );
  }
}
