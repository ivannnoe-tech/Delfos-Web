import 'dart:async';

import 'package:delfos_web/core/error/app_error.dart';
import 'package:delfos_web/features/data_catalog/application/data_catalog_config_provider.dart';
import 'package:delfos_web/features/data_catalog/application/data_catalog_providers.dart';
import 'package:delfos_web/features/data_catalog/domain/dashboard_definition.dart';
import 'package:delfos_web/features/data_catalog/domain/dashboard_preview_result.dart';
import 'package:delfos_web/features/data_catalog/domain/preview_table.dart';
import 'package:delfos_web/features/data_catalog/presentation/widgets/dashboard_definition_detail_panel.dart';
import 'package:delfos_web/features/data_catalog/presentation/widgets/dashboard_preview_demo_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows full screen preview action in the detail panel',
      (tester) async {
    await tester.pumpWidget(_detailApp(overrides: _baseOverrides));
    await tester.pumpAndSettle();

    expect(find.text('Abrir preview em tela cheia'), findsOneWidget);
    expect(find.text('mode=demo'), findsNothing);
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
    expect(find.text('Dashboard Preview Demo'), findsOneWidget);
    expect(find.text('mode=demo'), findsOneWidget);
    expect(find.textContaining('Dados demonstrativos'), findsOneWidget);
    expect(find.text('commercial_dashboard_demo'), findsWidgets);
    expect(find.text('Widgets ready'), findsOneWidget);
    expect(find.text('2'), findsWidgets);
  });

  testWidgets('renders metric and table widget data', (tester) async {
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
    expect(find.text('Valor demo'), findsOneWidget);
    expect(find.text('1000'), findsWidgets);
    expect(find.text('Tabela de pedidos'), findsOneWidget);
    expect(find.text('Tabela demo'), findsOneWidget);
    expect(find.text('query-1'), findsOneWidget);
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
    expect(find.text('degraded: query não encontrada'), findsOneWidget);
    expect(find.text('Nenhum valor demonstrativo.'), findsOneWidget);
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
  sectionCount: 1,
  widgetCount: 2,
  filterCount: 0,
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
      ],
      meta: const {'widgetsCount': 2, 'readyWidgetsCount': 2},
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

Widget _detailApp({required List<Override> overrides}) {
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: DashboardDefinitionDetailPanel(definition: _dashboard),
        ),
      ),
    ),
  );
}

Widget _previewApp({required List<Override> overrides}) {
  return ProviderScope(
    overrides: overrides,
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
