import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/tokens.dart';
import '../../../shared/widgets/delfos_widgets.dart';
import '../application/data_catalog_config_provider.dart';
import '../application/data_catalog_providers.dart';
import '../domain/dashboard_definition.dart';
import 'widgets/dashboard_definition_detail_panel.dart';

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
        child: const DelfosLoadingState(
          message: 'Carregando definicoes de dashboards',
        ),
      ),
      error: (error, stackTrace) => _StateScaffold(
        onRefresh: () => ref.invalidate(dashboardDefinitionsProvider),
        child: CatalogErrorView(
          error: error,
          onRetry: () => ref.invalidate(dashboardDefinitionsProvider),
        ),
      ),
      data: (items) => _buildContent(items),
    );
  }

  Widget _buildContent(List<DashboardDefinition> items) {
    final filtered = _filter(items);
    final implicitSelection =
        MediaQuery.sizeOf(context).width >= DelfosBreakpoints.mobile;
    final selected = _selectedDefinition(
      filtered,
      implicitSelection: implicitSelection,
    );

    return CatalogPageScaffold(
      title: 'Definicoes de dashboards',
      description:
          'Layouts, secoes e widgets declarativos para builders futuros.',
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
          description: 'visibilidade padrao',
          icon: Icons.business_outlined,
          tone: CatalogBadgeTone.primary,
        ),
        CatalogStat(
          label: 'Secoes',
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
            label: 'Visibilidade',
            selectedValue: _selectedVisibility,
            options: buildFilterOptions(
              items.map((item) => item.visibility),
              allLabel: 'Todas',
            ),
            onSelected: (value) => setState(() => _selectedVisibility = value),
          ),
        ],
      ),
      content: CatalogTwoPaneLayout(
        list: CatalogEntityList(
          emptyTitle: items.isEmpty
              ? 'Nenhuma definicao encontrada'
              : 'Nenhuma definicao corresponde aos filtros',
          emptyDescription: items.isEmpty
              ? 'Crie dashboard definitions na API para este tenant.'
              : 'Ajuste a busca ou remova filtros para ampliar os resultados.',
          children: [
            for (final definition in filtered)
              CatalogEntityCard(
                title: definition.name,
                subtitle: definition.dashboardKey,
                description: definition.description,
                isSelected: selected?.id == definition.id,
                onTap: () => setState(() => _selectedId = definition.id),
                onTrailingAction: () => _openPreview(definition.id),
                trailingActionTooltip: 'Abrir preview em tela cheia',
                badges: [
                  CatalogBadge(
                    label: definition.status,
                    tone: statusTone(definition.status),
                  ),
                  CatalogBadge(
                    label: definition.visibility,
                    tone: typeTone(definition.visibility),
                  ),
                ],
                metrics: [
                  CatalogMetric(
                    label: 'Secoes',
                    value: '${definition.sectionCount}',
                  ),
                  CatalogMetric(
                    label: 'Widgets',
                    value: '${definition.widgetCount}',
                  ),
                  CatalogMetric(
                    label: 'Filtros',
                    value: '${definition.filterCount}',
                  ),
                ],
                tags: safeCatalogTags(definition.tags),
              ),
          ],
        ),
        detail: selected == null
            ? null
            : DashboardDefinitionDetailPanel(definition: selected),
      ),
    );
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
      title: 'Definicoes de dashboards',
      description:
          'Layouts, secoes e widgets declarativos para builders futuros.',
      totalLabel: 'dashboards',
      totalValue: 0,
      stats: const [],
      onRefresh: onRefresh,
      toolbar: const SizedBox.shrink(),
      content: SizedBox(height: 360, child: child),
    );
  }
}
