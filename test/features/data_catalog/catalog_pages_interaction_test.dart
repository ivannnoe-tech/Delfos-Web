import 'package:delfos_web/core/router/routes.dart';
import 'package:delfos_web/features/data_catalog/application/data_catalog_config_provider.dart';
import 'package:delfos_web/features/data_catalog/application/dataset_field_mappings_provider.dart';
import 'package:delfos_web/features/data_catalog/application/data_catalog_providers.dart';
import 'package:delfos_web/features/data_catalog/application/dashboard_definition_readiness_provider.dart';
import 'package:delfos_web/features/data_catalog/domain/dashboard_definition.dart';
import 'package:delfos_web/features/data_catalog/domain/dataset.dart';
import 'package:delfos_web/features/data_catalog/domain/query_definition.dart';
import 'package:delfos_web/features/data_catalog/presentation/dashboard_definitions_page.dart';
import 'package:delfos_web/features/data_catalog/presentation/datasets_page.dart';
import 'package:delfos_web/features/data_catalog/presentation/query_definitions_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('catalog pages render in narrow layout without overflow',
      (tester) async {
    await _setViewport(tester, const Size(390, 900));

    await tester.pumpWidget(
      _TestApp(
        home: const DatasetsPage(),
        overrides: _catalogOverrides,
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Pedidos de venda'), findsWidgets);

    await tester.pumpWidget(
      _TestApp(
        home: const QueryDefinitionsPage(),
        overrides: _catalogOverrides,
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Visao geral de vendas'), findsWidgets);
    final queryCardTitle = find.text('Visao geral de vendas').first;
    await tester.ensureVisible(queryCardTitle);
    await tester.tap(queryCardTitle);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Executar Preview Demo'));
    expect(find.text('Executar Preview Demo'), findsOneWidget);

    await tester.pumpWidget(
      _TestApp(
        home: const DashboardDefinitionsPage(),
        overrides: _catalogOverrides,
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Dashboard comercial'), findsWidgets);
    expect(find.byTooltip('Abrir preview em tela cheia'), findsWidgets);
  });

  testWidgets('datasets search and filters update the visible list',
      (tester) async {
    await tester.pumpWidget(
      _TestApp(
        home: const DatasetsPage(),
        overrides: [
          dataCatalogConfigProvider.overrideWith((ref) => _readyConfig),
          datasetsProvider.overrideWith((ref) async => _datasets),
          datasetFieldMappingsProvider.overrideWith(
            (ref, dataset) async => const [],
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pedidos de venda'), findsWidgets);
    expect(find.text('Estoque atual'), findsWidgets);

    await tester.enterText(find.byType(TextField), 'inventory');
    await tester.pumpAndSettle();

    expect(find.text('Pedidos de venda'), findsNothing);
    expect(find.text('Estoque atual'), findsWidgets);

    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    final activeFilter = find.widgetWithText(FilterChip, 'active 1');
    await tester.ensureVisible(activeFilter);
    await tester.tap(activeFilter);
    await tester.pumpAndSettle();

    expect(find.text('Pedidos de venda'), findsWidgets);
    expect(find.text('Estoque atual'), findsNothing);
  });

  testWidgets('query definitions filter by type', (tester) async {
    await tester.pumpWidget(
      _TestApp(
        home: const QueryDefinitionsPage(),
        overrides: [
          dataCatalogConfigProvider.overrideWith((ref) => _readyConfig),
          queryDefinitionsProvider.overrideWith((ref) async => _queries),
        ],
      ),
    );
    await tester.pumpAndSettle();

    final tableFilter = find.widgetWithText(FilterChip, 'table 1');
    await tester.ensureVisible(tableFilter);
    await tester.tap(tableFilter);
    await tester.pumpAndSettle();

    expect(find.text('Visao geral de vendas'), findsNothing);
    expect(find.text('Tabela de pedidos'), findsWidgets);
  });

  testWidgets('dashboard definitions filter by visibility', (tester) async {
    await tester.pumpWidget(
      _TestApp(
        home: const DashboardDefinitionsPage(),
        overrides: [
          dataCatalogConfigProvider.overrideWith((ref) => _readyConfig),
          dashboardDefinitionsProvider.overrideWith((ref) async => _dashboards),
          _dashboardReadinessOverride,
        ],
      ),
    );
    await tester.pumpAndSettle();

    final privateFilter = find.widgetWithText(FilterChip, 'private 1');
    await tester.ensureVisible(privateFilter);
    await tester.tap(privateFilter);
    await tester.pumpAndSettle();

    expect(find.text('Dashboard comercial'), findsNothing);
    expect(find.text('Dashboard financeiro'), findsWidgets);
  });

  testWidgets('dashboard definitions show declarative detail panel',
      (tester) async {
    await tester.pumpWidget(
      _TestApp(
        home: const DashboardDefinitionsPage(),
        overrides: [
          dataCatalogConfigProvider.overrideWith((ref) => _readyConfig),
          dashboardDefinitionsProvider.overrideWith((ref) async => _dashboards),
          _dashboardReadinessOverride,
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Resumo'), findsOneWidget);
    expect(find.text('Preview Demo'), findsOneWidget);
    expect(find.text('Queries / Prontidao'), findsOneWidget);
    expect(find.text('Dashboard comercial'), findsWidgets);
    expect(find.text('Dashboard financeiro'), findsWidgets);
  });

  testWidgets('dashboard card arrow navigates to preview route',
      (tester) async {
    final router = GoRouter(
      initialLocation: AppRoutes.dashboardDefinitions.path,
      routes: [
        GoRoute(
          path: AppRoutes.dashboardDefinitions.path,
          builder: (context, state) {
            return const Scaffold(body: DashboardDefinitionsPage());
          },
        ),
        GoRoute(
          path: AppRoutes.dashboardDefinitionPreview.path,
          builder: (context, state) {
            return Scaffold(
              body: Text(
                'preview ${state.pathParameters['dashboardDefinitionId']}',
              ),
            );
          },
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dataCatalogConfigProvider.overrideWith((ref) => _readyConfig),
          dashboardDefinitionsProvider.overrideWith((ref) async => _dashboards),
          _dashboardReadinessOverride,
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    final previewAction = find.byTooltip('Abrir preview em tela cheia').first;
    await tester.ensureVisible(previewAction);
    await tester.tap(previewAction);
    await tester.pumpAndSettle();

    expect(find.text('preview dashboard-1'), findsOneWidget);
  });
}

Future<void> _setViewport(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

const _readyConfig = DataCatalogConfig(
  adminKey: 'dev-only-admin-key',
  tenantId: 'tenant-1',
  actorId: 'actor-1',
  actorRole: 'owner',
);

final _catalogOverrides = <Override>[
  dataCatalogConfigProvider.overrideWith((ref) => _readyConfig),
  datasetsProvider.overrideWith((ref) async => _datasets),
  datasetFieldMappingsProvider.overrideWith(
    (ref, dataset) async => const [],
  ),
  queryDefinitionsProvider.overrideWith((ref) async => _queries),
  dashboardDefinitionsProvider.overrideWith((ref) async => _dashboards),
  _dashboardReadinessOverride,
];

final _dashboardReadinessOverride =
    dashboardDefinitionReadinessProvider.overrideWith(
  (ref, definition) async {
    return DashboardDefinitionReadiness(
      definition: definition,
      widgets: [
        for (final widget in definition.widgets)
          DashboardWidgetReadiness(
            declaration: DashboardWidgetDeclaration.fromMap(widget),
            query: null,
            queryReadiness: null,
          ),
      ],
    );
  },
);

const _datasets = [
  Dataset(
    id: 'dataset-1',
    tenantId: 'tenant-1',
    datasetKey: 'sales_orders',
    name: 'Pedidos de venda',
    status: 'active',
    sourceType: 'api',
    refreshMode: 'manual',
    schemaMode: 'declared',
    fieldCount: 2,
    timeField: 'created_at',
    tags: ['sales', 'orders'],
  ),
  Dataset(
    id: 'dataset-2',
    tenantId: 'tenant-1',
    datasetKey: 'inventory_snapshot',
    name: 'Estoque atual',
    status: 'draft',
    sourceType: 'manual',
    refreshMode: 'none',
    schemaMode: 'dynamic',
    fieldCount: 1,
    tags: ['inventory'],
  ),
];

const _queries = [
  QueryDefinition(
    id: 'query-1',
    tenantId: 'tenant-1',
    datasetId: 'dataset-1',
    queryKey: 'sales_overview',
    name: 'Visao geral de vendas',
    status: 'active',
    type: 'metric',
    metricCount: 1,
    dimensionCount: 1,
    filterCount: 1,
    tags: ['sales'],
  ),
  QueryDefinition(
    id: 'query-2',
    tenantId: 'tenant-1',
    datasetId: 'dataset-1',
    queryKey: 'orders_table',
    name: 'Tabela de pedidos',
    status: 'draft',
    type: 'table',
    metricCount: 0,
    dimensionCount: 4,
    filterCount: 2,
    tags: ['orders'],
  ),
];

const _dashboards = [
  DashboardDefinition(
    id: 'dashboard-1',
    tenantId: 'tenant-1',
    dashboardKey: 'sales_dashboard',
    name: 'Dashboard comercial',
    status: 'active',
    visibility: 'tenant',
    sectionCount: 1,
    widgetCount: 3,
    filterCount: 1,
    widgets: [
      {
        'widgetKey': 'kpi_sales',
        'title': 'KPI de vendas',
        'type': 'metric_card',
        'queryDefinitionId': 'query-1',
      },
    ],
    tags: ['sales'],
  ),
  DashboardDefinition(
    id: 'dashboard-2',
    tenantId: 'tenant-1',
    dashboardKey: 'finance_dashboard',
    name: 'Dashboard financeiro',
    status: 'draft',
    visibility: 'private',
    sectionCount: 1,
    widgetCount: 2,
    filterCount: 1,
    tags: ['finance'],
  ),
];

class _TestApp extends StatelessWidget {
  const _TestApp({
    required this.home,
    required this.overrides,
  });

  final Widget home;
  final List<Override> overrides;

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        home: Scaffold(body: home),
      ),
    );
  }
}
