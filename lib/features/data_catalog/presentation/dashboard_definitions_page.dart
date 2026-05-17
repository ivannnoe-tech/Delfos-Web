import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/error/app_error.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/tokens.dart';
import '../../../shared/widgets/delfos_widgets.dart';
import '../../../shared/widgets/semantic/governance_status_badge.dart';
import '../application/data_catalog_config_provider.dart';
import '../application/data_catalog_providers.dart';
import '../data/repositories/data_catalog_repository.dart';
import '../domain/dashboard_definition.dart';
import '../domain/query_definition.dart';
import 'widgets/dashboard_definition_detail_panel.dart';
import 'widgets/dashboard_definition_form_drawer.dart';
import 'widgets/dashboard_definition_form_models.dart';

class DashboardDefinitionsPage extends ConsumerStatefulWidget {
  const DashboardDefinitionsPage({super.key});

  @override
  ConsumerState<DashboardDefinitionsPage> createState() =>
      _DashboardDefinitionsPageState();
}

class _DashboardDefinitionsPageState
    extends ConsumerState<DashboardDefinitionsPage> {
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
    final definitions = ref.watch(dashboardDefinitionsProvider);

    if (!config.canReadCatalog) {
      return _StateScaffold(
        onRefresh: () => ref.invalidate(dashboardDefinitionsProvider),
        child: DelfosConfigurationState(description: config.missingMessage),
      );
    }

    return definitions.when(
      loading: () => _StateScaffold(
        onRefresh: () => ref.invalidate(dashboardDefinitionsProvider),
        child: const CatalogListSkeleton(),
      ),
      error: (error, stackTrace) => _StateScaffold(
        onRefresh: () => ref.invalidate(dashboardDefinitionsProvider),
        child: CatalogErrorView(
          error: error,
          onRetry: () => ref.invalidate(dashboardDefinitionsProvider),
        ),
      ),
      data: (items) => _buildContent(items, config),
    );
  }

  Widget _buildContent(
    List<DashboardDefinition> items,
    DataCatalogConfig config,
  ) {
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
      title: 'Definições de dashboards',
      description:
          'Layouts, seções e widgets declarativos para builders futuros.',
      totalLabel: 'dashboards',
      totalValue: items.length,
      onRefresh: () => ref.invalidate(dashboardDefinitionsProvider),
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
          description: 'visibilidade padrão',
          icon: Icons.business_outlined,
          tone: CatalogBadgeTone.primary,
        ),
        CatalogStat(
          label: 'Seções',
          value:
              '${items.fold<int>(0, (sum, item) => sum + item.sectionCount)}',
          description: 'agrupamentos',
          icon: Icons.view_agenda_outlined,
          tone: CatalogBadgeTone.info,
        ),
        CatalogStat(
          label: 'Widgets',
          value: '${items.fold<int>(0, (sum, item) => sum + item.widgetCount)}',
          description: 'blocos declarados',
          icon: Icons.dashboard_customize_outlined,
          tone: CatalogBadgeTone.neutral,
        ),
      ],
      toolbar: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (config.canMutateDashboardDefinitions) ...[
            Align(
              alignment: Alignment.centerRight,
              child: DelfosButton(
                label: 'Novo dashboard',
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
          emptyIcon: Icons.dashboard_outlined,
          emptyActions: items.isEmpty && config.canMutateDashboardDefinitions
              ? [
                  PremiumStateAction(
                    label: 'Criar primeiro dashboard',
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
              ? 'Crie dashboard definitions declarativas para este tenant. '
                  'Nenhum runtime real é disparado.'
              : 'Ajuste a busca ou remova filtros para ampliar os resultados.',
          children: [
            for (final definition in filtered)
              CatalogEntityCard(
                title: definition.name,
                subtitle: definition.dashboardKey,
                keyMono: definition.dashboardKey,
                description: definition.description,
                leadingIcon: Icons.dashboard_outlined,
                leadingTone: typeTone(definition.visibility),
                isSelected: selected?.id == definition.id,
                onTap: () => setState(() => _selectedId = definition.id),
                onTrailingAction: () => _openPreview(definition.id),
                trailingActionTooltip: 'Abrir preview em tela cheia',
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
                    label: '${definition.widgetCount} widgets',
                    icon: Icons.dashboard_customize_outlined,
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
            : DashboardDefinitionDetailPanel(
                definition: selected,
                canMutate: config.canMutateDashboardDefinitions,
                mutationMessage: config.dashboardDefinitionMutationMessage,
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

  List<DashboardDefinition> _filter(List<DashboardDefinition> items) {
    return items.where((item) {
      final matchesSearch = matchesCatalogSearch(
        query: _searchController.text,
        name: item.name,
        key: item.dashboardKey,
        tags: item.tags,
      );
      final matchesStatus =
          _selectedStatus == allFilterValue || item.status == _selectedStatus;
      final matchesVisibility = _selectedVisibility == allFilterValue ||
          item.visibility == _selectedVisibility;

      return matchesSearch && matchesStatus && matchesVisibility;
    }).toList(growable: false);
  }

  DashboardDefinition? _selectedDefinition(
    List<DashboardDefinition> items, {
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

  void _openPreview(String dashboardDefinitionId) {
    context.go(
      AppRoutes.dashboardDefinitionPreviewPath(dashboardDefinitionId),
    );
  }

  Future<void> _createDefinition(DataCatalogConfig config) async {
    final queries = await _loadQueries();
    if (queries == null) {
      return;
    }

    final result = await _showForm(
      title: 'Novo dashboard declarativo',
      submitLabel: 'Criar dashboard',
      queries: queries,
    );
    if (result == null) {
      return;
    }

    await _runMutation(
      () async {
        final created = await ref
            .read(dataCatalogRepositoryProvider)
            .createDashboardDefinition(result.toDraft(config.tenantId));
        if (mounted) {
          setState(() => _selectedId = created.id);
        }
        _refresh();
      },
      fallbackMessage: 'Não foi possível criar a dashboard definition.',
    );
  }

  Future<void> _editDefinition(DashboardDefinition definition) async {
    final queries = await _loadQueries();
    if (queries == null) {
      return;
    }

    final result = await _showForm(
      title: 'Editar dashboard declarativo',
      submitLabel: 'Salvar dashboard',
      queries: queries,
      initialDefinition: definition,
    );
    if (result == null) {
      return;
    }

    await _runMutation(
      () async {
        final updated = await ref
            .read(dataCatalogRepositoryProvider)
            .updateDashboardDefinition(
              tenantId: definition.tenantId,
              dashboardDefinitionId: definition.id,
              update: result.toUpdate(),
            );
        if (mounted) {
          setState(() => _selectedId = updated.id);
        }
        _refresh();
      },
      fallbackMessage: 'Não foi possível atualizar a dashboard definition.',
    );
  }

  Future<void> _confirmArchive(DashboardDefinition definition) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Arquivar dashboard definition'),
        content: const Text(
          'A dashboard definition será arquivada de forma declarativa. '
          'Nenhum dashboard real será executado e nenhum dado externo será validado.',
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
            .read(dataCatalogRepositoryProvider)
            .archiveDashboardDefinition(
              tenantId: definition.tenantId,
              dashboardDefinitionId: definition.id,
            );
        if (mounted) {
          setState(() => _selectedId = null);
        }
        _refresh();
      },
      fallbackMessage: 'Não foi possível arquivar a dashboard definition.',
    );
  }

  Future<List<QueryDefinition>?> _loadQueries() async {
    try {
      return await ref.read(queryDefinitionsProvider.future);
    } catch (error) {
      final appError = error is AppError ? error : null;
      final message = [
        appError?.message ?? 'Não foi possível carregar query definitions.',
        if (appError?.requestId != null) 'Request ID: ${appError!.requestId}',
        if (appError?.correlationId != null)
          'Correlation ID: ${appError!.correlationId}',
      ].join('\n');
      _showSafeMessage(message);
      return null;
    }
  }

  Future<DashboardDefinitionFormResult?> _showForm({
    required String title,
    required String submitLabel,
    required List<QueryDefinition> queries,
    DashboardDefinition? initialDefinition,
  }) {
    return DashboardDefinitionFormDrawer.show(
      context,
      title: title,
      submitLabel: submitLabel,
      queries: queries,
      initialDefinition: initialDefinition,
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

  void _refresh() => ref.invalidate(dashboardDefinitionsProvider);

  void _showSafeMessage(String message) {
    if (!mounted) {
      return;
    }

    DelfosToast.showError(context, message: message);
  }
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
      title: 'Definições de dashboards',
      description:
          'Layouts, seções e widgets declarativos para builders futuros.',
      totalLabel: 'dashboards',
      totalValue: 0,
      stats: const [],
      onRefresh: onRefresh,
      toolbar: const SizedBox.shrink(),
      content: child,
    );
  }
}
