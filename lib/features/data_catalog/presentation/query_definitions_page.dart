import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_error.dart';
import '../../../core/theme/tokens.dart';
import '../../../shared/widgets/delfos_widgets.dart';
import '../../../shared/widgets/semantic/governance_status_badge.dart';
import '../application/data_catalog_config_provider.dart';
import '../application/data_catalog_providers.dart';
import '../data/repositories/data_catalog_repository.dart';
import '../domain/dataset.dart';
import '../domain/query_definition.dart';
import 'widgets/query_definition_detail_panel.dart';
import 'widgets/query_definition_form_drawer.dart';
import 'widgets/query_definition_form_models.dart';

class QueryDefinitionsPage extends ConsumerStatefulWidget {
  const QueryDefinitionsPage({super.key});

  @override
  ConsumerState<QueryDefinitionsPage> createState() =>
      _QueryDefinitionsPageState();
}

class _QueryDefinitionsPageState extends ConsumerState<QueryDefinitionsPage> {
  final _searchController = TextEditingController();
  String _selectedStatus = allFilterValue;
  String _selectedType = allFilterValue;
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
    final definitions = ref.watch(queryDefinitionsProvider);

    if (!config.canReadCatalog) {
      return _StateScaffold(
        onRefresh: () => ref.invalidate(queryDefinitionsProvider),
        child: DelfosConfigurationState(description: config.missingMessage),
      );
    }

    return definitions.when(
      loading: () => _StateScaffold(
        onRefresh: () => ref.invalidate(queryDefinitionsProvider),
        child: const CatalogListSkeleton(),
      ),
      error: (error, stackTrace) => _StateScaffold(
        onRefresh: () => ref.invalidate(queryDefinitionsProvider),
        child: CatalogErrorView(
          error: error,
          onRetry: () => ref.invalidate(queryDefinitionsProvider),
        ),
      ),
      data: (items) => _buildContent(items, config),
    );
  }

  Widget _buildContent(List<QueryDefinition> items, DataCatalogConfig config) {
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
      title: 'Definições de queries',
      description:
          'Camada semântica declarativa para métricas, dimensões e filtros.',
      totalLabel: 'queries',
      totalValue: items.length,
      onRefresh: () => ref.invalidate(queryDefinitionsProvider),
      stats: [
        CatalogStat(
          label: 'Ativas',
          value: "${items.where((item) => item.status == 'active').length}",
          description: 'status active',
          icon: Icons.check_circle_outline,
          tone: CatalogBadgeTone.success,
        ),
        CatalogStat(
          label: 'Métricas',
          value: '${items.fold<int>(0, (sum, item) => sum + item.metricCount)}',
          description: 'campos agregados',
          icon: Icons.functions_outlined,
          tone: CatalogBadgeTone.primary,
        ),
        CatalogStat(
          label: 'Dimensões',
          value:
              '${items.fold<int>(0, (sum, item) => sum + item.dimensionCount)}',
          description: 'recortes declarados',
          icon: Icons.category_outlined,
          tone: CatalogBadgeTone.info,
        ),
        CatalogStat(
          label: 'Filtros',
          value: '${items.fold<int>(0, (sum, item) => sum + item.filterCount)}',
          description: 'controles futuros',
          icon: Icons.filter_alt_outlined,
          tone: CatalogBadgeTone.neutral,
        ),
      ],
      toolbar: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (config.canMutateQueryDefinitions) ...[
            Align(
              alignment: Alignment.centerRight,
              child: DelfosButton(
                label: 'Nova query',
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
                label: 'Tipo',
                selectedValue: _selectedType,
                options: buildFilterOptions(
                  items.map((item) => item.type),
                  allLabel: 'Todos',
                ),
                onSelected: (value) => setState(() => _selectedType = value),
              ),
            ],
          ),
        ],
      ),
      content: CatalogTwoPaneLayout(
        list: CatalogEntityList(
          isFiltered: items.isNotEmpty,
          onClearFilters: _clearFilters,
          emptyIcon: Icons.terminal_outlined,
          emptyActions: items.isEmpty && config.canMutateQueryDefinitions
              ? [
                  PremiumStateAction(
                    label: 'Criar primeira query',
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
              ? 'Crie query definitions declarativas para este tenant. '
                  'Nenhuma query real é executada.'
              : 'Ajuste a busca ou remova filtros para ampliar os resultados.',
          children: [
            for (final definition in filtered)
              CatalogEntityCard(
                title: definition.name,
                subtitle: definition.queryKey,
                keyMono: definition.queryKey,
                description: definition.description,
                leadingIcon: Icons.terminal_outlined,
                leadingTone: typeTone(definition.type),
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
                    label: definition.type,
                    tone: typeTone(definition.type),
                  ),
                ],
                metaItems: [
                  CatalogMetaItem(
                    label: '${definition.metricCount} métricas',
                    icon: Icons.functions_outlined,
                  ),
                  CatalogMetaItem(
                    label: '${definition.dimensionCount} dimensões',
                    icon: Icons.category_outlined,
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
            : QueryDefinitionDetailPanel(
                definition: selected,
                canMutate: config.canMutateQueryDefinitions,
                mutationMessage: config.queryDefinitionMutationMessage,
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
      _selectedType = allFilterValue;
      _govFilter = GovernanceFilter.all;
    });
  }

  List<QueryDefinition> _filter(List<QueryDefinition> items) {
    return items.where((item) {
      final matchesSearch = matchesCatalogSearch(
        query: _searchController.text,
        name: item.name,
        key: item.queryKey,
        tags: item.tags,
      );
      final matchesStatus =
          _selectedStatus == allFilterValue || item.status == _selectedStatus;
      final matchesType =
          _selectedType == allFilterValue || item.type == _selectedType;

      return matchesSearch && matchesStatus && matchesType;
    }).toList(growable: false);
  }

  QueryDefinition? _selectedDefinition(
    List<QueryDefinition> items, {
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
    final datasets = await _loadDatasets();
    if (datasets == null) {
      return;
    }

    final result = await _showForm(
      title: 'Nova query declarativa',
      submitLabel: 'Criar query',
      datasets: datasets,
    );
    if (result == null) {
      return;
    }

    await _runMutation(
      () async {
        final created = await ref
            .read(dataCatalogRepositoryProvider)
            .createQueryDefinition(result.toDraft(config.tenantId));
        if (mounted) {
          setState(() => _selectedId = created.id);
        }
        _refresh();
      },
      fallbackMessage: 'Não foi possível criar a query definition.',
    );
  }

  Future<void> _editDefinition(QueryDefinition definition) async {
    final datasets = await _loadDatasets();
    if (datasets == null) {
      return;
    }

    final result = await _showForm(
      title: 'Editar query declarativa',
      submitLabel: 'Salvar query',
      datasets: datasets,
      initialDefinition: definition,
    );
    if (result == null) {
      return;
    }

    await _runMutation(
      () async {
        final updated =
            await ref.read(dataCatalogRepositoryProvider).updateQueryDefinition(
                  tenantId: definition.tenantId,
                  queryDefinitionId: definition.id,
                  update: result.toUpdate(),
                );
        if (mounted) {
          setState(() => _selectedId = updated.id);
        }
        _refresh();
      },
      fallbackMessage: 'Não foi possível atualizar a query definition.',
    );
  }

  Future<List<Dataset>?> _loadDatasets() async {
    try {
      return await ref.read(datasetsProvider.future);
    } catch (error) {
      final appError = error is AppError ? error : null;
      final message = [
        appError?.message ?? 'Não foi possível carregar datasets.',
        if (appError?.requestId != null) 'Request ID: ${appError!.requestId}',
        if (appError?.correlationId != null)
          'Correlation ID: ${appError!.correlationId}',
      ].join('\n');
      _showSafeMessage(message);
      return null;
    }
  }

  Future<QueryDefinitionFormResult?> _showForm({
    required String title,
    required String submitLabel,
    required List<Dataset> datasets,
    QueryDefinition? initialDefinition,
  }) {
    return QueryDefinitionFormDrawer.show(
      context,
      title: title,
      submitLabel: submitLabel,
      datasets: datasets,
      initialDefinition: initialDefinition,
    );
  }

  Future<void> _confirmArchive(QueryDefinition definition) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Arquivar query definition'),
        content: const Text(
          'A query definition será arquivada de forma declarativa. Nenhuma '
          'query real será executada e nenhum dado externo será validado.',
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
        await ref.read(dataCatalogRepositoryProvider).archiveQueryDefinition(
              tenantId: definition.tenantId,
              queryDefinitionId: definition.id,
            );
        if (mounted) {
          setState(() => _selectedId = null);
        }
        _refresh();
      },
      fallbackMessage: 'Não foi possível arquivar a query definition.',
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

  void _refresh() => ref.invalidate(queryDefinitionsProvider);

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
      title: 'Definições de queries',
      description:
          'Camada semântica declarativa para métricas, dimensões e filtros.',
      totalLabel: 'queries',
      totalValue: 0,
      stats: const [],
      onRefresh: onRefresh,
      toolbar: const SizedBox.shrink(),
      content: child,
    );
  }
}
