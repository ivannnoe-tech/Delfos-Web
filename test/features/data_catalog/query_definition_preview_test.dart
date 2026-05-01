import 'dart:async';

import 'package:delfos_web/core/error/app_error.dart';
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
    expect(find.text('mode=demo'), findsNothing);
  });

  testWidgets('shows loading state while query preview loads', (tester) async {
    final completer = Completer<QueryPreviewResult>();

    await tester.pumpWidget(
      _testApp(
        overrides: [
          ..._baseOverrides,
          queryPreviewFamilyProvider('query-1').overrideWith(
            (ref) => completer.future,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await _tapPreviewButton(tester);
    await tester.pump();

    expect(find.text('Carregando preview demo da query'), findsOneWidget);

    completer.complete(_demoResult);
    await tester.pumpAndSettle();
  });

  testWidgets('tapping button triggers preview and shows demo header',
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
    expect(find.text('Query Preview Demo'), findsWidgets);
    expect(find.text('mode=demo'), findsOneWidget);
    expect(
      find.textContaining('Dados demonstrativos gerados pela API para preview'),
      findsOneWidget,
    );
    expect(find.text('queryKey'), findsOneWidget);
    expect(find.text('sales_overview_demo'), findsWidgets);
    expect(find.text('generatedAt'), findsOneWidget);
    expect(find.text('2026-04-30T00:00:00.000Z'), findsOneWidget);
    expect(find.text('rowCount'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('source'), findsOneWidget);
    expect(find.text('demo-generator'), findsOneWidget);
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

    expect(find.text('Dados demonstrativos'), findsOneWidget);
    expect(find.text('Receita'), findsWidgets);
    expect(find.text('Valor vazio'), findsWidgets);
    expect(find.text('1000'), findsWidgets);
    expect(find.text('-'), findsWidgets);
  });

  testWidgets('shows safe error state when preview fails', (tester) async {
    await tester.pumpWidget(
      _testApp(
        overrides: [
          ..._baseOverrides,
          queryPreviewFamilyProvider('query-1').overrideWith(
            (ref) async => throw Exception('API indisponivel with raw token'),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await _tapPreviewButton(tester);
    await tester.pumpAndSettle();

    expect(find.text('Executar Preview Demo'), findsNothing);
    expect(find.text('Não foi possível gerar o preview demo.'), findsOneWidget);
    expect(find.textContaining('raw token'), findsNothing);
  });

  testWidgets('preserves request and correlation ids in app errors',
      (tester) async {
    await tester.pumpWidget(
      _testApp(
        overrides: [
          ..._baseOverrides,
          queryPreviewFamilyProvider('query-1').overrideWith(
            (ref) async => throw const AppError(
              type: AppErrorType.unavailable,
              message: 'Serviço indisponível.',
              requestId: 'req-query-1',
              correlationId: 'corr-query-1',
            ),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await _tapPreviewButton(tester);
    await tester.pumpAndSettle();

    expect(find.text('Não foi possível gerar o preview demo.'), findsOneWidget);
    expect(find.textContaining('Request ID: req-query-1'), findsOneWidget);
    expect(find.textContaining('Correlation ID: corr-query-1'), findsOneWidget);
  });

  testWidgets('shows configuration incomplete state', (tester) async {
    await tester.pumpWidget(
      _testApp(
        overrides: [
          ..._baseOverrides,
          queryPreviewFamilyProvider('query-1').overrideWith(
            (ref) async => throw const AppError(
              type: AppErrorType.configurationIncomplete,
              message: 'Configure tenantId para carregar o preview demo.',
            ),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await _tapPreviewButton(tester);
    await tester.pumpAndSettle();

    expect(find.text('Configuração incompleta'), findsOneWidget);
    expect(
      find.text('Configure tenantId para carregar o preview demo.'),
      findsOneWidget,
    );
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
    expect(find.text('mode=demo'), findsOneWidget);
    expect(find.text('rowCount'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
  });

  testWidgets('keeps technical details collapsed by default', (tester) async {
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

    expect(find.text('Detalhes técnicos'), findsOneWidget);
    expect(find.text('debugTrace'), findsNothing);
    expect(find.text('hidden technical value'), findsNothing);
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
    PreviewColumn(key: 'empty_value', label: 'Valor vazio', type: 'string'),
  ],
  rows: [
    {'revenue': 1000, 'empty_value': null},
    {'revenue': 2000, 'empty_value': ''},
    {'revenue': 3000, 'empty_value': 'ok'},
  ],
  meta: const {
    'source': 'demo-generator',
    'debugTrace': 'hidden technical value',
  },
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
