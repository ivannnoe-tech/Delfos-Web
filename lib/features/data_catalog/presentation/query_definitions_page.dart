import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/tokens.dart';
import '../../../shared/widgets/delfos_widgets.dart';
import '../application/data_catalog_config_provider.dart';
import '../application/data_catalog_providers.dart';
import '../domain/query_definition.dart';
import 'widgets/catalog_error_view.dart';
import 'widgets/catalog_formatters.dart';
import 'widgets/query_definition_detail_panel.dart';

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
        child: const DelfosLoadingState(
          message: 'Carregando definicoes de consultas',
        ),
      ),
      error: (error, stackTrace) => _StateScaffold(
        onRefresh: () => ref.invalidate(queryDefinitionsProvider),
        child: CatalogErrorView(
          error: error,
          onRetry: () => ref.invalidate(queryDefinitionsProvider),
        ),
      ),
      data: (items) => _buildContent(items),
    );
  }

  Widget _buildContent(List<QueryDefinition> items) {
    final filtered = _filter(items);
    final implicitSelection =
        MediaQuery.sizeOf(context).width >= DelfosBreakpoints.mobile;
    final selected = _selectedDefinition(
      filtered,
      implicitSelection: implicitSelection,
    );

    return CatalogPageScaffold(
      title: 'Definicoes de consultas',
      description:
          'Camada semantica declarativa para metricas, dimensoes e filtros.',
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
          label: 'Metricas',
          value: '${items.fold<int>(0, (sum, item) => sum + item.metricCount)}',
          description: 'campos agregados',
          icon: Icons.functions_outlined,
          tone: CatalogBadgeTone.primary,
        ),
        CatalogStat(
          label: 'Dimensoes',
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
      toolbar: CatalogToolbar(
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
      content: CatalogTwoPaneLayout(
        list: CatalogEntityList(
          emptyTitle: items.isEmpty
              ? 'Nenhuma definicao encontrada'
              : 'Nenhuma definicao corresponde aos filtros',
          emptyDescription: items.isEmpty
              ? 'Crie query definitions na API para este tenant.'
              : 'Ajuste a busca ou remova filtros para ampliar os resultados.',
          children: [
            for (final definition in filtered)
              CatalogEntityCard(
                title: definition.name,
                subtitle: definition.queryKey,
                description: definition.description,
                isSelected: selected?.id == definition.id,
                onTap: () => setState(() => _selectedId = definition.id),
                badges: [
                  CatalogBadge(
                    label: definition.status,
                    tone: statusTone(definition.status),
                  ),
                  CatalogBadge(
                    label: definition.type,
                    tone: typeTone(definition.type),
                  ),
                ],
                metrics: [
                  CatalogMetric(
                    label: 'Metricas',
                    value: '${definition.metricCount}',
                  ),
                  CatalogMetric(
                    label: 'Dimensoes',
                    value: '${definition.dimensionCount}',
                  ),
                  CatalogMetric(
                    label: 'Filtros',
                    value: '${definition.filterCount}',
                  ),
                ],
                tags: definition.tags,
              ),
          ],
        ),
        detail: selected == null
            ? null
            : QueryDefinitionDetailPanel(definition: selected),
      ),
    );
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
      title: 'Definicoes de consultas',
      description:
          'Camada semantica declarativa para metricas, dimensoes e filtros.',
      totalLabel: 'queries',
      totalValue: 0,
      stats: const [],
      onRefresh: onRefresh,
      toolbar: const SizedBox.shrink(),
      content: SizedBox(height: 360, child: child),
    );
  }
}
