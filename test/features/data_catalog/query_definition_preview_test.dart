import 'package:delfos_web/features/data_catalog/application/data_catalog_config_provider.dart';
import 'package:delfos_web/features/data_catalog/application/data_catalog_providers.dart';
import 'package:delfos_web/features/data_catalog/domain/preview_table.dart';
import 'package:delfos_web/features/data_catalog/domain/query_definition.dart';
import 'package:delfos_web/features/data_catalog/domain/query_preview_result.dart';
import 'package:delfos_web/features/data_catalog/presentation/widgets/query_definition_detail_panel.dart';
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
          queryPreviewFamilyProvider('query-1').overrideWith(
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
    expect(find.text('3 linha(s)'), findsOneWidget);
  });

  testWidgets('preview shows column headers and row values', (tester) async {
    await tester.pumpWidget(
      _testApp(
        overrides: [
          ..._baseOverrides,
          queryPreviewFamilyProvider('query-1').overrideWith(
            (ref) async => _demoResult,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await _tapPreviewButton(tester);
    await tester.pumpAndSettle();

    expect(find.text('Receita'), findsWidgets);
    expect(find.text('1000'), findsWidgets);
  });

  testWidgets('shows error state when preview fails', (tester) async {
    await tester.pumpWidget(
      _testApp(
        overrides: [
          ..._baseOverrides,
          queryPreviewFamilyProvider('query-1').overrideWith(
            (ref) async => throw Exception('API indisponível'),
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

  testWidgets('shows empty state when preview returns no rows', (tester) async {
    await tester.pumpWidget(
      _testApp(
        overrides: [
          ..._baseOverrides,
          queryPreviewFamilyProvider('query-1').overrideWith(
            (ref) async => _emptyResult,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await _tapPreviewButton(tester);
    await tester.pumpAndSettle();

    expect(find.text('Nenhuma linha gerada no preview.'), findsOneWidget);
  });
}

const _query = QueryDefinition(
  id: 'query-1',
  tenantId: 'tenant-1',
  datasetId: 'dataset-1',
  queryKey: 'sales_overview_demo',
  name: 'Visão geral de vendas',
  status: 'active',
  type: 'metric',
  metricCount: 1,
  dimensionCount: 0,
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

final _demoResult = QueryPreviewResult(
  mode: 'demo',
  queryDefinitionId: 'query-1',
  queryKey: 'sales_overview_demo',
  generatedAt: '2026-04-30T00:00:00.000Z',
  columns: const [
    PreviewColumn(key: 'revenue', label: 'Receita', type: 'number'),
  ],
  rows: [
    {'revenue': 1000},
    {'revenue': 2000},
    {'revenue': 3000},
  ],
  meta: const {},
);

final _emptyResult = QueryPreviewResult(
  mode: 'demo',
  queryDefinitionId: 'query-1',
  queryKey: 'sales_overview_demo',
  generatedAt: '2026-04-30T00:00:00.000Z',
  columns: const [],
  rows: const [],
  meta: const {},
);

Widget _testApp({required List<Override> overrides}) {
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: QueryDefinitionDetailPanel(definition: _query),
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
