import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/tokens.dart';
import '../../../shared/layout/delfos_page_scaffold.dart';
import '../../../shared/widgets/delfos_widgets.dart';
import '../../../shared/widgets/template/template_future_catalog_card.dart';
import '../../connections/application/connections_providers.dart';
import '../../connections/domain/connection.dart';
import '../../data_catalog/application/data_catalog_providers.dart';
import '../../data_catalog/domain/dashboard_definition.dart';
import '../../data_catalog/domain/dataset.dart';
import '../../data_catalog/domain/query_definition.dart';
import '../../field_mappings/application/field_mappings_providers.dart';
import '../../field_mappings/domain/field_mapping.dart';
import '../../report_definitions/application/report_definitions_providers.dart';
import '../../report_definitions/domain/report_definition.dart';
import '../../semantic_models/application/semantic_models_providers.dart';

/// Catalog Hub — aggregates all 6 asset providers into a single
/// governance-aware dashboard with health summary and per-type cards.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final datasetsAsync = ref.watch(datasetsProvider);
    final queriesAsync = ref.watch(queryDefinitionsProvider);
    final dashboardsAsync = ref.watch(dashboardDefinitionsProvider);
    final fieldMappingsAsync = ref.watch(fieldMappingsProvider);
    final reportsAsync = ref.watch(reportDefinitionsProvider);
    final connectionsAsync = ref.watch(connectionsProvider);
    final semanticModelsAsync = ref.watch(semanticModelsProvider);

    // All loading → show loading state.
    final allLoading = datasetsAsync.isLoading &&
        queriesAsync.isLoading &&
        dashboardsAsync.isLoading &&
        fieldMappingsAsync.isLoading &&
        reportsAsync.isLoading &&
        connectionsAsync.isLoading;

    if (allLoading) {
      return DelfosPageScaffold(
        title: 'Catálogo Analítico',
        description: 'Hub governado de ativos analíticos — visão consolidada.',
        actions: [
          DelfosButton(
            label: 'Status da API',
            icon: Icons.monitor_heart_outlined,
            onPressed: () => context.go(AppRoutes.apiStatus.path),
          ),
        ],
        child: const DelfosLoadingState(),
      );
    }

    // All errored → show error state.
    final allErrored = datasetsAsync.hasError &&
        queriesAsync.hasError &&
        dashboardsAsync.hasError &&
        fieldMappingsAsync.hasError &&
        reportsAsync.hasError &&
        connectionsAsync.hasError;

    if (allErrored) {
      return DelfosPageScaffold(
        title: 'Catálogo Analítico',
        description: 'Hub governado de ativos analíticos — visão consolidada.',
        actions: [
          DelfosButton(
            label: 'Status da API',
            icon: Icons.monitor_heart_outlined,
            onPressed: () => context.go(AppRoutes.apiStatus.path),
          ),
        ],
        child: DelfosErrorState(
          title: 'Erro ao carregar catálogo',
          description:
              'Não foi possível obter os dados. Verifique a conexão com a API.',
          onRetry: () {
            ref.invalidate(datasetsProvider);
            ref.invalidate(queryDefinitionsProvider);
            ref.invalidate(dashboardDefinitionsProvider);
            ref.invalidate(fieldMappingsProvider);
            ref.invalidate(reportDefinitionsProvider);
            ref.invalidate(connectionsProvider);
          },
        ),
      );
    }

    // Partially loaded — use whatever is available.
    final datasets = datasetsAsync.valueOrNull ?? [];
    final queries = queriesAsync.valueOrNull ?? [];
    final dashboards = dashboardsAsync.valueOrNull ?? [];
    final fieldMappings = fieldMappingsAsync.valueOrNull ?? [];
    final reports = reportsAsync.valueOrNull ?? [];
    final connections = connectionsAsync.valueOrNull ?? [];
    final semanticModels = semanticModelsAsync.valueOrNull ?? [];

    return DelfosPageScaffold(
      title: 'Catálogo Analítico',
      description: 'Hub governado de ativos analíticos — visão consolidada.',
      actions: [
        DelfosButton(
          label: 'Status da API',
          icon: Icons.monitor_heart_outlined,
          onPressed: () => context.go(AppRoutes.apiStatus.path),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CatalogHealthSummary(
            data: _buildHealthData(
              datasets,
              queries,
              dashboards,
              fieldMappings,
              reports,
              connections,
            ),
            onNavigate: (route) => context.go(route),
          ),
          const SizedBox(height: DelfosSpacing.xl),
          Row(
            children: [
              Icon(
                Icons.grid_view,
                size: DelfosIconSizes.md,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: DelfosSpacing.xs),
              Text(
                'Ativos por tipo',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
          const SizedBox(height: DelfosSpacing.md),
          Wrap(
            spacing: DelfosSpacing.md,
            runSpacing: DelfosSpacing.md,
            children: [
              _constrainedCard(
                child: CatalogHubSection(
                  title: 'Datasets',
                  icon: Icons.storage,
                  tone: CatalogBadgeTone.primary,
                  totalCount: datasets.length,
                  activeCount:
                      datasets.where((d) => d.status == 'active').length,
                  draftCount: datasets.where((d) => d.status == 'draft').length,
                  description: 'Fontes de dados declarativas',
                  warningCount: datasets
                      .where(
                        (d) => d.description == null || d.description!.isEmpty,
                      )
                      .length,
                  withDescriptionCount: datasets
                      .where(
                        (d) =>
                            d.description != null && d.description!.isNotEmpty,
                      )
                      .length,
                  onViewAll: () => context.go(AppRoutes.datasets.path),
                ),
              ),
              _constrainedCard(
                child: CatalogHubSection(
                  title: 'Consultas',
                  icon: Icons.query_stats,
                  tone: CatalogBadgeTone.info,
                  totalCount: queries.length,
                  activeCount:
                      queries.where((q) => q.status == 'active').length,
                  draftCount: queries.where((q) => q.status == 'draft').length,
                  description: 'Definições de consulta semântica',
                  warningCount: queries
                      .where(
                        (q) => q.description == null || q.description!.isEmpty,
                      )
                      .length,
                  withDescriptionCount: queries
                      .where(
                        (q) =>
                            q.description != null && q.description!.isNotEmpty,
                      )
                      .length,
                  onViewAll: () => context.go(AppRoutes.queryDefinitions.path),
                ),
              ),
              _constrainedCard(
                child: CatalogHubSection(
                  title: 'Dashboards',
                  icon: Icons.dashboard,
                  tone: CatalogBadgeTone.success,
                  totalCount: dashboards.length,
                  activeCount:
                      dashboards.where((d) => d.status == 'active').length,
                  draftCount:
                      dashboards.where((d) => d.status == 'draft').length,
                  description: 'Painéis visuais declarativos',
                  warningCount: dashboards
                      .where(
                        (d) => d.description == null || d.description!.isEmpty,
                      )
                      .length,
                  withDescriptionCount: dashboards
                      .where(
                        (d) =>
                            d.description != null && d.description!.isNotEmpty,
                      )
                      .length,
                  onViewAll: () =>
                      context.go(AppRoutes.dashboardDefinitions.path),
                ),
              ),
              _constrainedCard(
                child: CatalogHubSection(
                  title: 'Mapeamentos',
                  icon: Icons.swap_horiz,
                  tone: CatalogBadgeTone.warning,
                  totalCount: fieldMappings.length,
                  activeCount:
                      fieldMappings.where((f) => f.status == 'active').length,
                  draftCount: 0,
                  description: 'De-Para de campos',
                  onViewAll: () => context.go(AppRoutes.fieldMappings.path),
                ),
              ),
              _constrainedCard(
                child: CatalogHubSection(
                  title: 'Relatórios',
                  icon: Icons.description,
                  tone: CatalogBadgeTone.neutral,
                  totalCount: reports.length,
                  activeCount:
                      reports.where((r) => r.status == 'active').length,
                  draftCount: reports.where((r) => r.status == 'draft').length,
                  description: 'Definições de relatório',
                  warningCount: reports
                      .where(
                        (r) => r.description == null || r.description!.isEmpty,
                      )
                      .length,
                  withDescriptionCount: reports
                      .where(
                        (r) =>
                            r.description != null && r.description!.isNotEmpty,
                      )
                      .length,
                  onViewAll: () => context.go(AppRoutes.reportDefinitions.path),
                ),
              ),
              _constrainedCard(
                child: CatalogHubSection(
                  title: 'Conexões',
                  icon: Icons.cable,
                  tone: CatalogBadgeTone.info,
                  totalCount: connections.length,
                  activeCount:
                      connections.where((c) => c.status == 'active').length,
                  draftCount: 0,
                  description: 'Fontes de dados configuradas',
                  onViewAll: () => context.go(AppRoutes.connections.path),
                ),
              ),
              _constrainedCard(
                child: CatalogHubSection(
                  title: 'Camada Semântica',
                  icon: Icons.schema,
                  tone: CatalogBadgeTone.primary,
                  totalCount: semanticModels.length,
                  activeCount: semanticModels
                      .where(
                        (m) =>
                            m.status == 'verified' || m.status == 'certified',
                      )
                      .length,
                  draftCount:
                      semanticModels.where((m) => m.status == 'draft').length,
                  description: 'Modelos semânticos declarativos',
                  warningCount: semanticModels
                      .where(
                        (m) => m.description == null || m.description!.isEmpty,
                      )
                      .length,
                  withDescriptionCount: semanticModels
                      .where(
                        (m) =>
                            m.description != null && m.description!.isNotEmpty,
                      )
                      .length,
                  onViewAll: () => context.go(AppRoutes.semanticModels.path),
                ),
              ),
            ],
          ),
          const SizedBox(height: DelfosSpacing.xl),
          Row(
            children: [
              Icon(
                Icons.auto_awesome_mosaic_outlined,
                size: DelfosIconSizes.md,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: DelfosSpacing.xs),
              Text(
                'Reutilização e templates',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
          const SizedBox(height: DelfosSpacing.md),
          _constrainedCard(child: const TemplateFutureCatalogCard()),
          const SizedBox(height: DelfosSpacing.lg),
          Text(
            'Visão declarativa — sem execução real nesta fase.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontStyle: FontStyle.italic,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }

  // -- Helpers ----------------------------------------------------------------

  static Widget _constrainedCard({required Widget child}) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 320, maxWidth: 480),
      child: child,
    );
  }

  static CatalogHealthData _buildHealthData(
    List<Dataset> datasets,
    List<QueryDefinition> queries,
    List<DashboardDefinition> dashboards,
    List<FieldMapping> fieldMappings,
    List<ReportDefinition> reports,
    List<Connection> connections,
  ) {
    int active = 0;
    int draft = 0;
    int archived = 0;
    int withDesc = 0;
    int withTags = 0;
    int warnings = 0;

    // Datasets — have description, tags, and full status lifecycle.
    for (final d in datasets) {
      if (d.status == 'active') active++;
      if (d.status == 'draft') draft++;
      if (d.status == 'archived') archived++;
      if (d.description != null && d.description!.isNotEmpty) {
        withDesc++;
      } else {
        warnings++;
      }
      if (d.tags.isNotEmpty) withTags++;
    }

    // Query definitions — same shape as datasets.
    for (final q in queries) {
      if (q.status == 'active') active++;
      if (q.status == 'draft') draft++;
      if (q.status == 'archived') archived++;
      if (q.description != null && q.description!.isNotEmpty) {
        withDesc++;
      } else {
        warnings++;
      }
      if (q.tags.isNotEmpty) withTags++;
    }

    // Dashboard definitions — same shape as datasets.
    for (final d in dashboards) {
      if (d.status == 'active') active++;
      if (d.status == 'draft') draft++;
      if (d.status == 'archived') archived++;
      if (d.description != null && d.description!.isNotEmpty) {
        withDesc++;
      } else {
        warnings++;
      }
      if (d.tags.isNotEmpty) withTags++;
    }

    // Report definitions — same shape as datasets.
    for (final r in reports) {
      if (r.status == 'active') active++;
      if (r.status == 'draft') draft++;
      if (r.status == 'archived') archived++;
      if (r.description != null && r.description!.isNotEmpty) {
        withDesc++;
      } else {
        warnings++;
      }
      if (r.tags.isNotEmpty) withTags++;
    }

    // Field mappings — status only (no description/tags fields).
    for (final f in fieldMappings) {
      if (f.status == 'active') active++;
      if (f.status == 'inactive') archived++;
    }

    // Connections — status only (description from metadata getter, no tags).
    for (final c in connections) {
      if (c.status == 'active') active++;
      if (c.status == 'archived') archived++;
    }

    final totalAssets = datasets.length +
        queries.length +
        dashboards.length +
        fieldMappings.length +
        reports.length +
        connections.length;

    return CatalogHealthData(
      totalAssets: totalAssets,
      activeCount: active,
      draftCount: draft,
      archivedCount: archived,
      withDescription: withDesc,
      withTags: withTags,
      warningCount: warnings,
      typeBreakdown: [
        CatalogTypeCount(
          label: 'Datasets',
          icon: Icons.storage,
          count: datasets.length,
          activeCount: datasets.where((d) => d.status == 'active').length,
          route: AppRoutes.datasets.path,
        ),
        CatalogTypeCount(
          label: 'Consultas',
          icon: Icons.query_stats,
          count: queries.length,
          activeCount: queries.where((q) => q.status == 'active').length,
          route: AppRoutes.queryDefinitions.path,
        ),
        CatalogTypeCount(
          label: 'Dashboards',
          icon: Icons.dashboard,
          count: dashboards.length,
          activeCount: dashboards.where((d) => d.status == 'active').length,
          route: AppRoutes.dashboardDefinitions.path,
        ),
        CatalogTypeCount(
          label: 'Mapeamentos',
          icon: Icons.swap_horiz,
          count: fieldMappings.length,
          activeCount: fieldMappings.where((f) => f.status == 'active').length,
          route: AppRoutes.fieldMappings.path,
        ),
        CatalogTypeCount(
          label: 'Relatórios',
          icon: Icons.description,
          count: reports.length,
          activeCount: reports.where((r) => r.status == 'active').length,
          route: AppRoutes.reportDefinitions.path,
        ),
        CatalogTypeCount(
          label: 'Conexões',
          icon: Icons.cable,
          count: connections.length,
          activeCount: connections.where((c) => c.status == 'active').length,
          route: AppRoutes.connections.path,
        ),
      ],
    );
  }
}
