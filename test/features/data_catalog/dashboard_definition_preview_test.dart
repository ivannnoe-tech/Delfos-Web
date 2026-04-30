import 'package:delfos_web/features/data_catalog/application/data_catalog_config_provider.dart';
import 'package:delfos_web/features/data_catalog/application/data_catalog_providers.dart';
import 'package:delfos_web/features/data_catalog/domain/dashboard_definition.dart';
import 'package:delfos_web/features/data_catalog/domain/dashboard_preview_result.dart';
import 'package:delfos_web/features/data_catalog/domain/preview_table.dart';
import 'package:delfos_web/features/data_catalog/presentation/widgets/dashboard_definition_detail_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows Executar Preview Demo button before request',
      (tester) async {
    await tester.pumpWidget(_testApp(overrides: _baseOverrides));
    await tester.pumpAndSettle();

    expect(find.text('Executar Preview Demo'), findsOneWidget);
    expect(find.text('modo: demo'), findsNothing);
  });

  testWidgets('tapping button triggers preview and shows mode badge',
      (tester) async {
    await tester.pumpWidget(
      _testApp(
        overrides: [
          ..._baseOverrides,
          dashboardPreviewFamilyProvider('dashboard-1').overrideWith(
            (ref) async => _demoResult,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await _tapPreviewButton(tester);
    await tester.pumpAndSettle();

    expect(find.text('Executar Preview Demo'), findsNothing);
    expect(find.text('modo: demo'), findsOneWidget);
    expect(find.text('2 widget(s)'), findsOneWidget);
  });

  testWidgets('preview shows widget titles', (tester) async {
    await tester.pumpWidget(
      _testApp(
        overrides: [
          ..._baseOverrides,
          dashboardPreviewFamilyProvider('dashboard-1').overrideWith(
            (ref) async => _demoResult,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await _tapPreviewButton(tester);
    await tester.pumpAndSettle();

    expect(find.text('KPI de vendas'), findsOneWidget);
    expect(find.text('Tabela de pedidos'), findsOneWidget);
  });

  testWidgets('shows degraded badge on degraded widget', (tester) async {
    await tester.pumpWidget(
      _testApp(
        overrides: [
          ..._baseOverrides,
          dashboardPreviewFamilyProvider('dashboard-1').overrideWith(
            (ref) async => _degradedResult,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await _tapPreviewButton(tester);
    await tester.pumpAndSettle();

    expect(find.text('degradado'), findsOneWidget);
    expect(find.text('query não encontrada'), findsOneWidget);
  });

  testWidgets('shows error state when preview fails', (tester) async {
    await tester.pumpWidget(
      _testApp(
        overrides: [
          ..._baseOverrides,
          dashboardPreviewFamilyProvider('dashboard-1').overrideWith(
            (ref) async => throw Exception('timeout'),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await _tapPreviewButton(tester);
    await tester.pumpAndSettle();

    expect(find.text('Executar Preview Demo'), findsNothing);
    expect(find.text('Não foi possível gerar o preview demo.'), findsOneWidget);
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

final _baseOverrides = <Override>[
  dataCatalogConfigProvider.overrideWith((ref) => _readyConfig),
];

final _column = const PreviewColumn(key: 'value', label: 'Valor', type: 'number');

DashboardPreviewResult get _demoResult => DashboardPreviewResult(
      mode: 'demo',
      dashboardDefinitionId: 'dashboard-1',
      dashboardKey: 'commercial_dashboard_demo',
      generatedAt: '2026-04-30T00:00:00.000Z',
      widgets: [
        DashboardPreviewWidget(
          widgetKey: 'kpi_sales',
          title: 'KPI de vendas',
          type: 'kpi',
          status: 'ready',
          visualization: const {},
          data: PreviewTableData(
            columns: [_column],
            rows: [
              {'value': 1000},
            ],
          ),
        ),
        DashboardPreviewWidget(
          widgetKey: 'orders_table',
          title: 'Tabela de pedidos',
          type: 'table',
          status: 'ready',
          visualization: const {},
          data: PreviewTableData(
            columns: [_column],
            rows: [
              {'value': 200},
            ],
          ),
        ),
      ],
      meta: const {},
    );

DashboardPreviewResult get _degradedResult => DashboardPreviewResult(
      mode: 'demo',
      dashboardDefinitionId: 'dashboard-1',
      dashboardKey: 'commercial_dashboard_demo',
      generatedAt: '2026-04-30T00:00:00.000Z',
      widgets: [
        DashboardPreviewWidget(
          widgetKey: 'kpi_sales',
          title: 'KPI de vendas',
          type: 'kpi',
          status: 'degraded',
          reason: 'query não encontrada',
          visualization: const {},
          data: PreviewTableData(columns: const [], rows: const []),
        ),
      ],
      meta: const {},
    );

Widget _testApp({required List<Override> overrides}) {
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

Future<void> _tapPreviewButton(WidgetTester tester) async {
  final button = find.text('Executar Preview Demo');
  await tester.ensureVisible(button);
  await tester.tap(button);
}
