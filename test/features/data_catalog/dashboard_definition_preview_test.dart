import 'dart:async';

import 'package:delfos_web/core/error/app_error.dart';
import 'package:delfos_web/core/router/routes.dart';
import 'package:delfos_web/features/data_catalog/application/data_catalog_config_provider.dart';
import 'package:delfos_web/features/data_catalog/application/data_catalog_providers.dart';
import 'package:delfos_web/features/data_catalog/application/dashboard_definition_readiness_provider.dart';
import 'package:delfos_web/features/data_catalog/application/query_definition_readiness_provider.dart';
import 'package:delfos_web/features/data_catalog/domain/dashboard_definition.dart';
import 'package:delfos_web/features/data_catalog/domain/dashboard_preview_result.dart';
import 'package:delfos_web/features/data_catalog/domain/dataset.dart';
import 'package:delfos_web/features/data_catalog/domain/preview_table.dart';
import 'package:delfos_web/features/data_catalog/domain/query_definition.dart';
import 'package:delfos_web/features/field_mappings/domain/field_mapping.dart';
import 'package:delfos_web/features/data_catalog/presentation/widgets/dashboard_definition_detail_panel.dart';
import 'package:delfos_web/features/data_catalog/presentation/widgets/dashboard_preview_demo_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('shows full screen preview action in the detail panel',
      (tester) async {
    await tester.pumpWidget(_detailApp(overrides: _detailOverrides()));
    await tester.pumpAndSettle();

    expect(find.text('Abrir preview em tela cheia'), findsOneWidget);
    expect(find.text('mode=demo'), findsNothing);
  });

  testWidgets('shows dashboard readiness with related query and dataset',
      (tester) async {
    await tester.pumpWidget(_detailApp(overrides: _detailOverrides()));
    await tester.pumpAndSettle();

    expect(find.text('Queries / Prontidão'), findsOneWidget);
    expect(find.text('Dashboard declarativo'), findsOneWidget);
    expect(find.text('Preview demonstrativo'), findsOneWidget);
    expect(find.text('Visao geral de vendas'), findsOneWidget);
    expect(find.text('sales_orders'), findsWidgets);
    expect(find.text('1 active de 2'), findsOneWidget);
    expect(find.text('1 incompletos'), findsOneWidget);
    expect(
      find.textContaining('Runtime real sera fase futura'),
      findsOneWidget,
    );
    expect(
      find.textContaining('ainda nao foram validados contra fonte real'),
      findsOneWidget,
    );
  });

  testWidgets('shows neutral state when widget has no queryDefinitionId',
      (tester) async {
    await tester.pumpWidget(
      _detailApp(
        definition: _dashboardWithoutQuery,
        overrides: [
          ..._baseOverrides,
          dashboardDefinitionReadinessProvider(_dashboardWithoutQuery)
              .overrideWith((ref) async => _readinessWithoutQuery),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sem queryDefinitionId'), findsOneWidget);
    expect(find.text('Widget sem query relacionada'), findsOneWidget);
    expect(find.textContaining('nao infere relacao por nome'), findsOneWidget);
  });

  testWidgets('shows query without dataset as neutral readiness',
      (tester) async {
    await tester.pumpWidget(
      _detailApp(
        overrides: [
          ..._baseOverrides,
          dashboardDefinitionReadinessProvider(_dashboard).overrideWith(
            (ref) async => _readinessQueryWithoutDataset,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Query sem dataset'), findsOneWidget);
    expect(find.text('Dataset ID'), findsOneWidget);
    expect(find.text('Nao resolvido'), findsOneWidget);
    expect(find.text('0 active de 0'), findsOneWidget);
  });

  testWidgets('shows dataset without mappings', (tester) async {
    await tester.pumpWidget(
      _detailApp(
        overrides: [
          ..._baseOverrides,
          dashboardDefinitionReadinessProvider(_dashboard).overrideWith(
            (ref) async => _readinessWithoutMappings,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('0 mappings'), findsOneWidget);
    expect(find.text('0 active de 0'), findsOneWidget);
    expect(
      find.text('Nao inferivel sem mapeamentos retornados.'),
      findsOneWidget,
    );
  });

  testWidgets('dashboard readiness exposes safe CTAs', (tester) async {
    await tester.pumpWidget(_detailApp(overrides: _detailOverrides()));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Abrir Query Definitions').first);
    await tester.tap(find.text('Abrir Query Definitions').first);
    await tester.pumpAndSettle();
    expect(
      find.text('route ${AppRoutes.queryDefinitions.path}'),
      findsOneWidget,
    );

    await tester.pumpWidget(_detailApp(overrides: _detailOverrides()));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Abrir Datasets').first);
    await tester.tap(find.text('Abrir Datasets').first);
    await tester.pumpAndSettle();
    expect(find.text('route ${AppRoutes.datasets.path}'), findsOneWidget);

    await tester.pumpWidget(_detailApp(overrides: _detailOverrides()));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Abrir De-Para').first);
    await tester.tap(find.text('Abrir De-Para').first);
    await tester.pumpAndSettle();
    expect(
      find.text(
        'route ${AppRoutes.fieldMappings.path}?datasetKey=sales_orders',
      ),
      findsOneWidget,
    );

    await tester.pumpWidget(_detailApp(overrides: _detailOverrides()));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Abrir preview demo'));
    await tester.tap(find.text('Abrir preview demo'));
    await tester.pumpAndSettle();
    expect(
      find.text('route /catalog/dashboard-definitions/dashboard-1/preview'),
      findsOneWidget,
    );
  });

  testWidgets('shows loading state while dashboard readiness loads',
      (tester) async {
    final completer = Completer<DashboardDefinitionReadiness>();

    await tester.pumpWidget(
      _detailApp(
        overrides: [
          ..._baseOverrides,
          dashboardDefinitionReadinessProvider(_dashboard).overrideWith(
            (ref) => completer.future,
          ),
        ],
      ),
    );
    await tester.pump();

    expect(
      find.text('Verificando queries e prontidao declarativa'),
      findsOneWidget,
    );
  });

  testWidgets('shows sanitized readiness error with request identifiers',
      (tester) async {
    await tester.pumpWidget(
      _detailApp(
        overrides: [
          ..._baseOverrides,
          dashboardDefinitionReadinessProvider(_dashboard).overrideWith(
            (ref) => throw const AppError(
              type: AppErrorType.unavailable,
              message: 'Falha ao carregar prontidao.',
              requestId: 'req-ready',
              correlationId: 'corr-ready',
            ),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Nao foi possivel verificar a prontidao do dashboard'),
      findsOneWidget,
    );
    expect(find.textContaining('req-ready'), findsOneWidget);
    expect(find.textContaining('corr-ready'), findsOneWidget);
  });

  testWidgets('does not expose raw exception or sensitive metadata',
      (tester) async {
    const secretDashboard = DashboardDefinition(
      id: 'dashboard-1',
      tenantId: 'tenant-1',
      dashboardKey: 'secret_dashboard',
      name: 'Dashboard seguro',
      status: 'active',
      visibility: 'tenant',
      sectionCount: 0,
      widgetCount: 1,
      filterCount: 0,
      widgets: [
        {
          'widgetKey': 'token_widget',
          'title': 'Token widget',
          'queryDefinitionId': 'query-1',
          'apiKey': 'should-not-render',
        },
      ],
      metadata: {'clientSecret': 'should-not-render', 'owner': 'analytics'},
      settings: {'password': 'should-not-render', 'density': 'compact'},
      tags: [],
    );

    await tester.pumpWidget(
      _detailApp(
        definition: secretDashboard,
        overrides: [
          ..._baseOverrides,
          dashboardDefinitionReadinessProvider(secretDashboard).overrideWith(
            (ref) => throw Exception('raw secret stack detail'),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('raw secret stack detail'), findsNothing);
    expect(find.textContaining('should-not-render'), findsNothing);
    expect(find.text('owner'), findsOneWidget);
    expect(find.text('density'), findsOneWidget);
  });

  testWidgets('shows configuration incomplete for readiness config',
      (tester) async {
    await tester.pumpWidget(
      _detailApp(
        overrides: [
          dataCatalogConfigProvider.overrideWith((ref) => _missingConfig),
          dashboardDefinitionReadinessProvider(_dashboard).overrideWith(
            (ref) => throw AppError(
              type: AppErrorType.configurationIncomplete,
              message: _missingConfig.missingMessage,
            ),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Configure DELFOS_ADMIN_KEY e DELFOS_TENANT_ID via --dart-define.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('shows loading state while dashboard preview loads',
      (tester) async {
    final completer = Completer<DashboardPreviewResult>();

    await tester.pumpWidget(
      _previewApp(
        overrides: [
          ..._baseOverrides,
          dashboardPreviewFamilyProvider('dashboard-1').overrideWith(
            (ref) => completer.future,
          ),
        ],
      ),
    );
    await tester.pump();

    expect(find.text('Carregando preview demo do dashboard'), findsOneWidget);
  });

  testWidgets('shows explicit demo header and ready widgets', (tester) async {
    await tester.pumpWidget(
      _previewApp(
        overrides: [
          ..._baseOverrides,
          dashboardPreviewFamilyProvider('dashboard-1').overrideWith(
            (ref) async => _demoResult,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(Dialog), findsNothing);
    expect(find.text('Dashboard comercial'), findsOneWidget);
    expect(find.text('Preview Demo'), findsOneWidget);
    expect(find.text('mode=demo'), findsOneWidget);
    expect(find.textContaining('Dados demonstrativos'), findsOneWidget);
    expect(find.text('commercial_dashboard_demo'), findsWidgets);
    expect(find.text('Seções'), findsOneWidget);
    expect(find.text('Widgets ready'), findsOneWidget);
    expect(find.text('3 / 3'), findsOneWidget);
  });

  testWidgets('renders dashboard sections when sections exist', (tester) async {
    await tester.pumpWidget(
      _previewApp(
        overrides: [
          ..._baseOverrides,
          dashboardPreviewFamilyProvider('dashboard-1').overrideWith(
            (ref) async => _demoResult,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Visão geral demo'), findsOneWidget);
    expect(
      find.text('Indicadores principais do preview demo.'),
      findsOneWidget,
    );
    expect(find.text('Operação demo'), findsOneWidget);
    expect(find.text('Widgets sem seção'), findsNothing);
  });

  testWidgets('groups widgets in the matching declarative section',
      (tester) async {
    await tester.pumpWidget(
      _previewApp(
        overrides: [
          ..._baseOverrides,
          dashboardPreviewFamilyProvider('dashboard-1').overrideWith(
            (ref) async => _demoResult,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    final overview =
        find.byKey(const ValueKey('dashboard-preview-section-overview'));
    final operations =
        find.byKey(const ValueKey('dashboard-preview-section-operations'));

    expect(
      find.descendant(of: overview, matching: find.text('KPI de vendas')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: overview, matching: find.text('Evolução de vendas')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: operations, matching: find.text('Tabela de pedidos')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: overview, matching: find.text('Tabela de pedidos')),
      findsNothing,
    );
  });

  testWidgets('renders metric, chart and table widget data', (tester) async {
    await tester.pumpWidget(
      _previewApp(
        overrides: [
          ..._baseOverrides,
          dashboardPreviewFamilyProvider('dashboard-1').overrideWith(
            (ref) async => _demoResult,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('KPI de vendas'), findsOneWidget);
    expect(find.text('Valor'), findsWidgets);
    expect(find.text('1000'), findsWidgets);
    expect(find.text('Evolução de vendas'), findsOneWidget);
    expect(find.text('Representação demo'), findsOneWidget);
    expect(find.text('Dados do gráfico demo'), findsOneWidget);
    expect(find.text('Jan'), findsOneWidget);
    expect(find.text('Tabela de pedidos'), findsOneWidget);
    expect(find.text('Tabela demo'), findsOneWidget);
  });

  testWidgets('keeps technical details collapsed by default', (tester) async {
    await tester.pumpWidget(
      _previewApp(
        overrides: [
          ..._baseOverrides,
          dashboardPreviewFamilyProvider('dashboard-1').overrideWith(
            (ref) async => _demoResult,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Detalhes técnicos'), findsWidgets);
    expect(find.text('Widget key'), findsNothing);
    expect(find.text('query-1'), findsNothing);
    expect(find.text('kind'), findsNothing);

    final firstDetails = find.text('Detalhes técnicos').first;
    await tester.ensureVisible(firstDetails);
    await tester.tap(firstDetails);
    await tester.pumpAndSettle();

    expect(find.text('Widget key'), findsOneWidget);
    expect(find.text('query-1'), findsOneWidget);
    expect(find.text('kind'), findsOneWidget);
  });

  testWidgets('shows degraded widget without breaking the dashboard',
      (tester) async {
    await tester.pumpWidget(
      _previewApp(
        overrides: [
          ..._baseOverrides,
          dashboardPreviewFamilyProvider('dashboard-1').overrideWith(
            (ref) async => _degradedResult,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('degraded'), findsOneWidget);
    expect(find.text('Status degraded: query não encontrada'), findsOneWidget);
    expect(find.text('Nenhum valor demonstrativo.'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('dashboard-preview-section-overview')),
        matching: find.text('Widget degradado'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('renders unknown widget type with safe fallback', (tester) async {
    await tester.pumpWidget(
      _previewApp(
        overrides: [
          ..._baseOverrides,
          dashboardPreviewFamilyProvider('dashboard-1').overrideWith(
            (ref) async => _unknownResult,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Widget customizado'), findsOneWidget);
    expect(
      find.text('Tipo de widget ainda não suportado no preview demo.'),
      findsOneWidget,
    );
    expect(find.text('Dados demo'), findsOneWidget);
  });

  testWidgets('renders fallback section when widget section does not exist',
      (tester) async {
    await tester.pumpWidget(
      _previewApp(
        definitions: const [_dashboardWithMissingSection],
        overrides: [
          ..._baseOverrides,
          dashboardPreviewFamilyProvider('dashboard-1').overrideWith(
            (ref) async => _unknownResult,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    final fallback =
        find.byKey(const ValueKey('dashboard-preview-section-fallback'));

    expect(find.text('Visão geral demo'), findsOneWidget);
    expect(find.text('Widgets sem seção'), findsOneWidget);
    expect(
      find.descendant(of: fallback, matching: find.text('Widget customizado')),
      findsOneWidget,
    );
  });

  testWidgets('shows safe error message and preserves request identifiers',
      (tester) async {
    await tester.pumpWidget(
      _previewApp(
        overrides: [
          ..._baseOverrides,
          dashboardPreviewFamilyProvider('dashboard-1').overrideWith(
            (ref) => throw const AppError(
              type: AppErrorType.unavailable,
              message: 'A API está temporariamente indisponível.',
              requestId: 'req-1',
              correlationId: 'corr-1',
            ),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Não foi possível gerar o preview demo.'), findsOneWidget);
    expect(find.textContaining('req-1'), findsOneWidget);
    expect(find.textContaining('corr-1'), findsOneWidget);
  });

  testWidgets('does not expose raw exception text in generic errors',
      (tester) async {
    await tester.pumpWidget(
      _previewApp(
        overrides: [
          ..._baseOverrides,
          dashboardPreviewFamilyProvider('dashboard-1').overrideWith(
            (ref) async => throw Exception('timeout stack detail'),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Não foi possível gerar o preview demo.'), findsOneWidget);
    expect(find.textContaining('timeout stack detail'), findsNothing);
  });

  testWidgets('shows configuration incomplete when preview config is missing',
      (tester) async {
    await tester.pumpWidget(
      _previewApp(
        overrides: [
          dataCatalogConfigProvider.overrideWith((ref) => _missingConfig),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Configure DELFOS_ADMIN_KEY e DELFOS_TENANT_ID via --dart-define.',
      ),
      findsOneWidget,
    );
  });
}

const _dashboard = DashboardDefinition(
  id: 'dashboard-1',
  tenantId: 'tenant-1',
  dashboardKey: 'commercial_dashboard_demo',
  name: 'Dashboard comercial',
  status: 'active',
  visibility: 'tenant',
  sectionCount: 2,
  widgetCount: 3,
  filterCount: 0,
  sections: [
    {
      'id': 'overview',
      'title': 'Visão geral demo',
      'description': 'Indicadores principais do preview demo.',
      'metadata': {'density': 'compact'},
    },
    {
      'id': 'operations',
      'title': 'Operação demo',
      'description': 'Lista operacional demonstrativa.',
    },
  ],
  widgets: [
    {
      'widgetKey': 'kpi_sales',
      'title': 'KPI de vendas',
      'type': 'metric_card',
      'sectionId': 'overview',
      'queryDefinitionId': 'query-1',
    },
    {'widgetKey': 'sales_chart', 'sectionId': 'overview'},
    {'widgetKey': 'orders_table', 'sectionId': 'operations'},
  ],
  tags: [],
);

const _dashboardWithoutQuery = DashboardDefinition(
  id: 'dashboard-without-query',
  tenantId: 'tenant-1',
  dashboardKey: 'without_query',
  name: 'Dashboard sem query',
  status: 'draft',
  visibility: 'tenant',
  sectionCount: 0,
  widgetCount: 1,
  filterCount: 0,
  widgets: [
    {
      'widgetKey': 'orphan_widget',
      'title': 'Widget sem query',
      'type': 'metric_card',
    },
  ],
  tags: [],
);

const _dashboardWithMissingSection = DashboardDefinition(
  id: 'dashboard-1',
  tenantId: 'tenant-1',
  dashboardKey: 'commercial_dashboard_demo',
  name: 'Dashboard comercial',
  status: 'active',
  visibility: 'tenant',
  sectionCount: 1,
  widgetCount: 1,
  filterCount: 0,
  sections: [
    {
      'id': 'overview',
      'title': 'Visão geral demo',
    },
  ],
  widgets: [
    {'widgetKey': 'custom_widget', 'sectionId': 'missing-section'},
  ],
  tags: [],
);

const _readyConfig = DataCatalogConfig(
  adminKey: 'dev-only-admin-key',
  tenantId: 'tenant-1',
  actorId: 'actor-1',
  actorRole: 'owner',
);

const _missingConfig = DataCatalogConfig(
  adminKey: '',
  tenantId: '',
  actorId: '',
  actorRole: '',
);

final _baseOverrides = <Override>[
  dataCatalogConfigProvider.overrideWith((ref) => _readyConfig),
];

const _dataset = Dataset(
  id: 'dataset-1',
  tenantId: 'tenant-1',
  datasetKey: 'sales_orders',
  name: 'Pedidos de venda',
  status: 'active',
  sourceType: 'api',
  refreshMode: 'manual',
  schemaMode: 'declared',
  fieldCount: 2,
  tags: ['sales'],
);

const _query = QueryDefinition(
  id: 'query-1',
  tenantId: 'tenant-1',
  datasetId: 'dataset-1',
  queryKey: 'sales_overview',
  name: 'Visao geral de vendas',
  status: 'active',
  type: 'metric',
  metricCount: 1,
  dimensionCount: 1,
  filterCount: 0,
  tags: ['sales'],
  createdAt: '2026-04-30T00:00:00.000Z',
  updatedAt: '2026-05-01T00:00:00.000Z',
);

const _queryWithoutDataset = QueryDefinition(
  id: 'query-1',
  tenantId: 'tenant-1',
  datasetId: '',
  queryKey: 'without_dataset',
  name: 'Query sem dataset',
  status: 'draft',
  type: 'metric',
  metricCount: 0,
  dimensionCount: 0,
  filterCount: 0,
  tags: [],
);

const _activeMapping = FieldMapping(
  id: 'mapping-1',
  tenantId: 'tenant-1',
  datasetKey: 'sales_orders',
  sourcePath: 'order.total',
  targetField: 'total',
  targetType: 'number',
  required: true,
  status: 'active',
);

const _draftMapping = FieldMapping(
  id: 'mapping-2',
  tenantId: 'tenant-1',
  datasetKey: 'sales_orders',
  sourcePath: 'order.token',
  targetField: 'auth_token',
  targetType: 'string',
  required: false,
  status: 'draft',
);

final _readinessWithMappings = DashboardDefinitionReadiness(
  definition: _dashboard,
  widgets: const [
    DashboardWidgetReadiness(
      declaration: DashboardWidgetDeclaration(
        widgetKey: 'kpi_sales',
        title: 'KPI de vendas',
        type: 'metric_card',
        sectionKey: 'overview',
        queryDefinitionId: 'query-1',
      ),
      query: _query,
      queryReadiness: QueryDefinitionReadiness(
        datasetId: 'dataset-1',
        dataset: _dataset,
        mappings: [_activeMapping, _draftMapping],
      ),
    ),
    DashboardWidgetReadiness(
      declaration: DashboardWidgetDeclaration(
        widgetKey: 'sales_chart',
        title: '',
        type: '',
        sectionKey: 'overview',
        queryDefinitionId: null,
      ),
      query: null,
      queryReadiness: null,
    ),
    DashboardWidgetReadiness(
      declaration: DashboardWidgetDeclaration(
        widgetKey: 'orders_table',
        title: '',
        type: '',
        sectionKey: 'operations',
        queryDefinitionId: null,
      ),
      query: null,
      queryReadiness: null,
    ),
  ],
);

final _readinessWithoutQuery = DashboardDefinitionReadiness(
  definition: _dashboardWithoutQuery,
  widgets: const [
    DashboardWidgetReadiness(
      declaration: DashboardWidgetDeclaration(
        widgetKey: 'orphan_widget',
        title: 'Widget sem query',
        type: 'metric_card',
        sectionKey: '',
        queryDefinitionId: null,
      ),
      query: null,
      queryReadiness: null,
    ),
  ],
);

final _readinessQueryWithoutDataset = DashboardDefinitionReadiness(
  definition: _dashboard,
  widgets: const [
    DashboardWidgetReadiness(
      declaration: DashboardWidgetDeclaration(
        widgetKey: 'kpi_sales',
        title: 'KPI de vendas',
        type: 'metric_card',
        sectionKey: 'overview',
        queryDefinitionId: 'query-1',
      ),
      query: _queryWithoutDataset,
      queryReadiness: QueryDefinitionReadiness(
        datasetId: '',
        dataset: null,
        mappings: [],
      ),
    ),
  ],
);

final _readinessWithoutMappings = DashboardDefinitionReadiness(
  definition: _dashboard,
  widgets: const [
    DashboardWidgetReadiness(
      declaration: DashboardWidgetDeclaration(
        widgetKey: 'kpi_sales',
        title: 'KPI de vendas',
        type: 'metric_card',
        sectionKey: 'overview',
        queryDefinitionId: 'query-1',
      ),
      query: _query,
      queryReadiness: QueryDefinitionReadiness(
        datasetId: 'dataset-1',
        dataset: _dataset,
        mappings: [],
      ),
    ),
  ],
);

const _valueColumn = PreviewColumn(
  key: 'value',
  label: 'Valor',
  type: 'number',
);

const _orderColumn =
    PreviewColumn(key: 'order', label: 'Pedido', type: 'string');

DashboardPreviewResult get _demoResult => DashboardPreviewResult(
      mode: 'demo',
      dashboardDefinitionId: 'dashboard-1',
      dashboardKey: 'commercial_dashboard_demo',
      generatedAt: '2026-04-30T00:00:00.000Z',
      widgets: [
        DashboardPreviewWidget(
          widgetKey: 'kpi_sales',
          title: 'KPI de vendas',
          type: 'metric_card',
          queryDefinitionId: 'query-1',
          status: 'ready',
          visualization: const {'kind': 'number'},
          data: PreviewTableData(
            columns: const [_valueColumn],
            rows: const [
              {'value': 1000},
            ],
          ),
        ),
        DashboardPreviewWidget(
          widgetKey: 'orders_table',
          title: 'Tabela de pedidos',
          type: 'table',
          status: 'ready',
          visualization: const {'kind': 'table'},
          data: PreviewTableData(
            columns: const [_orderColumn, _valueColumn],
            rows: const [
              {'order': 'A-1', 'value': 200},
            ],
          ),
        ),
        DashboardPreviewWidget(
          widgetKey: 'sales_chart',
          title: 'Evolução de vendas',
          type: 'chart',
          queryDefinitionId: 'query-2',
          status: 'ready',
          visualization: const {
            'kind': 'bar',
            'xField': 'month',
            'yFields': ['value'],
          },
          data: PreviewTableData(
            columns: const [
              PreviewColumn(key: 'month', label: 'Mês', type: 'string'),
              _valueColumn,
            ],
            rows: const [
              {'month': 'Jan', 'value': 120},
              {'month': 'Fev', 'value': 180},
            ],
          ),
        ),
      ],
      meta: const {
        'dashboardTitle': 'Dashboard comercial',
        'widgetsCount': 3,
        'readyWidgetsCount': 3,
      },
    );

DashboardPreviewResult get _degradedResult => DashboardPreviewResult(
      mode: 'demo',
      dashboardDefinitionId: 'dashboard-1',
      dashboardKey: 'commercial_dashboard_demo',
      generatedAt: '2026-04-30T00:00:00.000Z',
      widgets: [
        DashboardPreviewWidget(
          widgetKey: 'kpi_sales',
          title: 'Widget degradado',
          type: 'number',
          status: 'degraded',
          reason: 'query não encontrada',
          visualization: const {},
          data: PreviewTableData(columns: const [], rows: const []),
        ),
      ],
      meta: const {'widgetsCount': 1, 'readyWidgetsCount': 0},
    );

DashboardPreviewResult get _unknownResult => DashboardPreviewResult(
      mode: 'demo',
      dashboardDefinitionId: 'dashboard-1',
      dashboardKey: 'commercial_dashboard_demo',
      generatedAt: '2026-04-30T00:00:00.000Z',
      widgets: [
        DashboardPreviewWidget(
          widgetKey: 'custom_widget',
          title: 'Widget customizado',
          type: 'custom',
          status: 'ready',
          visualization: const {'kind': 'custom'},
          data: PreviewTableData(
            columns: const [_orderColumn, _valueColumn],
            rows: const [
              {'order': 'A-1', 'value': 200},
            ],
          ),
        ),
      ],
      meta: const {'widgetsCount': 1, 'readyWidgetsCount': 1},
    );

List<Override> _detailOverrides() {
  return [
    ..._baseOverrides,
    dashboardDefinitionReadinessProvider(_dashboard).overrideWith(
      (ref) async => _readinessWithMappings,
    ),
  ];
}

Widget _detailApp({
  required List<Override> overrides,
  DashboardDefinition definition = _dashboard,
}) {
  final router = GoRouter(
    initialLocation: '/detail',
    routes: [
      GoRoute(
        path: '/detail',
        builder: (context, state) {
          return Scaffold(
            body: SingleChildScrollView(
              child: DashboardDefinitionDetailPanel(definition: definition),
            ),
          );
        },
      ),
      for (final path in [
        AppRoutes.queryDefinitions.path,
        AppRoutes.datasets.path,
        AppRoutes.fieldMappings.path,
      ])
        GoRoute(
          path: path,
          builder: (context, state) {
            final uri = state.uri;
            final query = uri.query.isEmpty ? '' : '?${uri.query}';
            return Scaffold(body: Text('route ${uri.path}$query'));
          },
        ),
      GoRoute(
        path: AppRoutes.dashboardDefinitionPreview.path,
        builder: (context, state) {
          final id = state.pathParameters['dashboardDefinitionId']!;
          return Scaffold(
            body: Text('route ${AppRoutes.dashboardDefinitionPreviewPath(id)}'),
          );
        },
      ),
    ],
  );

  return ProviderScope(
    overrides: overrides,
    child: MaterialApp.router(routerConfig: router),
  );
}

Widget _previewApp({
  required List<Override> overrides,
  List<DashboardDefinition> definitions = const [_dashboard],
}) {
  return ProviderScope(
    overrides: [
      dashboardDefinitionsProvider.overrideWith((ref) async => definitions),
      ...overrides,
    ],
    child: const MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: DashboardPreviewContent(
            dashboardDefinitionId: 'dashboard-1',
          ),
        ),
      ),
    ),
  );
}
