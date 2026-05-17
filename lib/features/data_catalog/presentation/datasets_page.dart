import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/tokens.dart';
import '../../../shared/widgets/delfos_widgets.dart';
import '../../../shared/widgets/semantic/governance_status_badge.dart';
import '../application/data_catalog_config_provider.dart';
import '../application/data_catalog_providers.dart';
import '../domain/dataset.dart';
import 'widgets/dataset_detail_panel.dart';

class DatasetsPage extends ConsumerStatefulWidget {
  const DatasetsPage({super.key});

  @override
  ConsumerState<DatasetsPage> createState() => _DatasetsPageState();
}

class _DatasetsPageState extends ConsumerState<DatasetsPage> {
  final _searchController = TextEditingController();
  String _selectedStatus = allFilterValue;
  String _selectedSourceType = allFilterValue;
  String _selectedSchemaMode = allFilterValue;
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
    final datasets = ref.watch(datasetsProvider);

    if (!config.canReadCatalog) {
      return _StateScaffold(
        onRefresh: () => ref.invalidate(datasetsProvider),
        child: DelfosConfigurationState(description: config.missingMessage),
      );
    }

    return datasets.when(
      loading: () => _StateScaffold(
        onRefresh: () => ref.invalidate(datasetsProvider),
        child: const CatalogListSkeleton(),
      ),
      error: (error, stackTrace) => _StateScaffold(
        onRefresh: () => ref.invalidate(datasetsProvider),
        child: CatalogErrorView(
          error: error,
          onRetry: () => ref.invalidate(datasetsProvider),
        ),
      ),
      data: (items) => _buildContent(items),
    );
  }

  Widget _buildContent(List<Dataset> items) {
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
    final selected = _selectedDataset(
      filtered,
      implicitSelection: implicitSelection,
    );

    return CatalogPageScaffold(
      title: 'Catálogo de datasets',
      description:
          'Recursos declarativos disponíveis para dashboards e relatórios.',
      totalLabel: 'datasets',
      totalValue: items.length,
      onRefresh: () => ref.invalidate(datasetsProvider),
      stats: [
        CatalogStat(
          label: 'Ativos',
          value: "${items.where((item) => item.status == 'active').length}",
          description: 'status active',
          icon: Icons.check_circle_outline,
          tone: CatalogBadgeTone.success,
        ),
        CatalogStat(
          label: 'Origem API',
          value: "${items.where((item) => item.sourceType == 'api').length}",
          description: 'sourceType api',
          icon: Icons.hub_outlined,
          tone: CatalogBadgeTone.primary,
        ),
        CatalogStat(
          label: 'Schema declarado',
          value:
              "${items.where((item) => item.schemaMode == 'declared').length}",
          description: 'schemaMode declared',
          icon: Icons.schema_outlined,
          tone: CatalogBadgeTone.info,
        ),
        CatalogStat(
          label: 'Campos',
          value: '${items.fold<int>(0, (sum, item) => sum + item.fieldCount)}',
          description: 'total declarado',
          icon: Icons.view_column_outlined,
          tone: CatalogBadgeTone.neutral,
        ),
      ],
      toolbar: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
                label: 'Origem',
                selectedValue: _selectedSourceType,
                options: buildFilterOptions(
                  items.map((item) => item.sourceType),
                  allLabel: 'Todas',
                ),
                onSelected: (value) =>
                    setState(() => _selectedSourceType = value),
              ),
              CatalogFilterChips(
                label: 'Schema',
                selectedValue: _selectedSchemaMode,
                options: buildFilterOptions(
                  items.map((item) => item.schemaMode),
                  allLabel: 'Todos',
                ),
                onSelected: (value) =>
                    setState(() => _selectedSchemaMode = value),
              ),
            ],
          ),
        ],
      ),
      content: CatalogTwoPaneLayout(
        list: CatalogEntityList(
          isFiltered: items.isNotEmpty,
          onClearFilters: _clearFilters,
          emptyIcon: Icons.storage_outlined,
          emptyFootnote: const PhaseSafeNotice(
            kind: PhaseNoticeKind.metadataOnly,
            compact: true,
          ),
          emptyTitle: items.isEmpty
              ? 'Nenhum dataset encontrado'
              : 'Nenhum dataset corresponde aos filtros',
          emptyDescription: items.isEmpty
              ? 'Crie datasets declarativos na API para este tenant. '
                  'Nenhuma execução real é disparada.'
              : 'Ajuste a busca ou remova filtros para ampliar os resultados.',
          children: [
            for (final dataset in filtered)
              CatalogEntityCard(
                title: dataset.name,
                subtitle: dataset.datasetKey,
                keyMono: dataset.datasetKey,
                description: dataset.description,
                leadingIcon: Icons.storage_outlined,
                leadingTone: typeTone(dataset.sourceType),
                isSelected: selected?.id == dataset.id,
                onTap: () => setState(() => _selectedId = dataset.id),
                badges: [
                  GovernanceStatusBadge(
                    status: dataset.status,
                    compact: true,
                  ),
                  CatalogBadge(
                    label: dataset.status,
                    tone: statusTone(dataset.status),
                  ),
                  CatalogBadge(
                    label: dataset.sourceType,
                    tone: typeTone(dataset.sourceType),
                  ),
                  CatalogBadge(
                    label: dataset.schemaMode,
                    tone: typeTone(dataset.schemaMode),
                  ),
                ],
                metaItems: [
                  CatalogMetaItem(
                    label: '${dataset.fieldCount} campos',
                    icon: Icons.view_column_outlined,
                  ),
                  CatalogMetaItem(
                    label: 'Tempo ${dataset.timeField ?? '-'}',
                    icon: Icons.schedule_outlined,
                  ),
                ],
                tags: safeCatalogTags(dataset.tags),
              ),
          ],
        ),
        detail: selected == null ? null : DatasetDetailPanel(dataset: selected),
      ),
    );
  }

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _selectedStatus = allFilterValue;
      _selectedSourceType = allFilterValue;
      _selectedSchemaMode = allFilterValue;
      _govFilter = GovernanceFilter.all;
    });
  }

  List<Dataset> _filter(List<Dataset> items) {
    return items.where((item) {
      final matchesSearch = matchesCatalogSearch(
        query: _searchController.text,
        name: item.name,
        key: item.datasetKey,
        tags: item.tags,
      );
      final matchesStatus =
          _selectedStatus == allFilterValue || item.status == _selectedStatus;
      final matchesSource = _selectedSourceType == allFilterValue ||
          item.sourceType == _selectedSourceType;
      final matchesSchema = _selectedSchemaMode == allFilterValue ||
          item.schemaMode == _selectedSchemaMode;

      return matchesSearch && matchesStatus && matchesSource && matchesSchema;
    }).toList(growable: false);
  }

  Dataset? _selectedDataset(
    List<Dataset> items, {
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
      title: 'Catálogo de datasets',
      description:
          'Recursos declarativos disponíveis para dashboards e relatórios.',
      totalLabel: 'datasets',
      totalValue: 0,
      stats: const [],
      onRefresh: onRefresh,
      toolbar: const SizedBox.shrink(),
      content: child,
    );
  }
}
