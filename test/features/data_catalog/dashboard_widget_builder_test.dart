import 'package:delfos_web/core/network/api_client.dart';
import 'package:delfos_web/features/data_catalog/application/data_catalog_config_provider.dart';
import 'package:delfos_web/features/data_catalog/application/data_catalog_providers.dart';
import 'package:delfos_web/features/data_catalog/application/dataset_field_mappings_provider.dart';
import 'package:delfos_web/features/data_catalog/data/clients/data_catalog_client.dart';
import 'package:delfos_web/features/data_catalog/data/repositories/data_catalog_repository.dart';
import 'package:delfos_web/features/data_catalog/domain/dashboard_definition.dart';
import 'package:delfos_web/features/data_catalog/domain/dataset.dart';
import 'package:delfos_web/features/data_catalog/domain/query_definition.dart';
import 'package:delfos_web/features/data_catalog/presentation/dashboard_definitions_page.dart';
import 'package:delfos_web/features/field_mappings/domain/field_mapping.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final cases = <_WidgetPresetCase>[
    const _WidgetPresetCase(
      presetLabel: 'KPI',
      expectedType: 'metric_card',
      expectedChartType: 'number',
    ),
    const _WidgetPresetCase(
      presetLabel: 'Chart',
      expectedType: 'chart',
      expectedChartType: 'bar',
    ),
    const _WidgetPresetCase(
      presetLabel: 'Table',
      expectedType: 'table',
      expectedChartType: 'table',
    ),
    const _WidgetPresetCase(
      presetLabel: 'Ranking',
      expectedType: 'chart',
      expectedChartType: 'bar',
      expectedFoundationPreset: 'ranking',
    ),
  ];

  for (final item in cases) {
    testWidgets('creates a dashboard with widget ${item.presetLabel}',
        (tester) async {
      final repository = _FakeDataCatalogRepository();

      await tester.pumpWidget(
        _TestApp(
          repository: repository,
          queries: const [_query],
          mappings: _mappings,
        ),
      );
      await tester.pumpAndSettle();

      await _openCreateForm(tester);
      await _addWidget(tester);
      await _selectPreset(tester, item.presetLabel);
      await _selectQuery(tester);

      expect(find.text('Widget declarativo'), findsOneWidget);
      expect(find.text('Preview visual'), findsOneWidget);
      expect(
        find.textContaining('Preview visual nao representa dado real'),
        findsOneWidget,
      );
      expect(find.text('Query: Visao geral de vendas'), findsOneWidget);
      expect(find.text('datasetKey: sales_orders'), findsOneWidget);
      expect(find.text('Mapeamentos encontrados: 1'), findsOneWidget);

      await tester.tap(find.text('Criar dashboard'));
      await tester.pumpAndSettle();

      final widget = repository.createdDraft!.widgets.single;
      expect(widget['type'], item.expectedType);
      expect(widget['queryDefinitionId'], 'query-1');
      expect(
        (widget['visualization'] as Map?)?['chartType'],
        item.expectedChartType,
      );
      expect(
        (widget['options'] as Map?)?['foundationPreset'],
        item.expectedFoundationPreset,
      );
    });
  }

  testWidgets('switching widget type removes ranking-only safe option',
      (tester) async {
    final repository = _FakeDataCatalogRepository();

    await tester.pumpWidget(
      _TestApp(
        repository: repository,
        queries: const [_query],
        mappings: const [],
      ),
    );
    await tester.pumpAndSettle();

    await _openCreateForm(tester);
    await _addWidget(tester);
    await _selectPreset(tester, 'Ranking');
    await _selectPreset(tester, 'Chart');
    await tester.tap(find.text('Criar dashboard'));
    await tester.pumpAndSettle();

    final widget = repository.createdDraft!.widgets.single;
    expect(widget['type'], 'chart');
    expect((widget['visualization'] as Map?)?['chartType'], 'bar');
    expect(
      (widget['options'] as Map?)?.containsKey('foundationPreset'),
      isFalse,
    );
  });

  testWidgets('sanitizes sensitive visual options before submit',
      (tester) async {
    final repository = _FakeDataCatalogRepository();

    await tester.pumpWidget(
      _TestApp(
        repository: repository,
        queries: const [_query],
        mappings: const [],
      ),
    );
    await tester.pumpAndSettle();

    await _openCreateForm(tester);
    await _addWidget(tester);
    await tester.ensureVisible(
      find.widgetWithText(TextFormField, 'Options seguros JSON'),
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Options seguros JSON'),
      '{"apiKey":"real-secret-value","showTrend":true}',
    );

    await tester.tap(find.text('Criar dashboard'));
    await tester.pumpAndSettle();

    final widget = repository.createdDraft!.widgets.single;
    expect(widget['options'], {'showTrend': true});
  });
}

Future<void> _openCreateForm(WidgetTester tester) async {
  await tester.tap(find.text('Novo dashboard'));
  await tester.pumpAndSettle();
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Dashboard key'),
    'widget_builder_dashboard',
  );
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Nome').first,
    'Dashboard Widget Builder',
  );
}

Future<void> _addWidget(WidgetTester tester) async {
  // Navigate to the Widgets tab where "Adicionar widget" lives
  await tester.tap(find.widgetWithText(Tab, 'Widgets'));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('Adicionar widget'));
  await tester.tap(find.text('Adicionar widget'));
  await tester.pumpAndSettle();
}

Future<void> _selectPreset(WidgetTester tester, String label) async {
  final field = find.byWidgetPredicate(
    (widget) =>
        widget is DropdownButtonFormField<String> &&
        widget.decoration.labelText == 'Tipo foundation',
  );
  await tester.ensureVisible(field);
  await tester.tap(field);
  await tester.pumpAndSettle();
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

Future<void> _selectQuery(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Sem queryDefinitionId').last);
  await tester.tap(find.text('Sem queryDefinitionId').last);
  await tester.pumpAndSettle();
  await tester.tap(find.textContaining('Visao geral de vendas').last);
  await tester.pumpAndSettle();
}

class _WidgetPresetCase {
  const _WidgetPresetCase({
    required this.presetLabel,
    required this.expectedType,
    required this.expectedChartType,
    this.expectedFoundationPreset,
  });

  final String presetLabel;
  final String expectedType;
  final String expectedChartType;
  final String? expectedFoundationPreset;
}

class _TestApp extends StatelessWidget {
  const _TestApp({
    required this.repository,
    required this.queries,
    required this.mappings,
  });

  final _FakeDataCatalogRepository repository;
  final List<QueryDefinition> queries;
  final List<FieldMapping> mappings;

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: [
        dataCatalogConfigProvider.overrideWith((ref) => _ownerConfig),
        dataCatalogRepositoryProvider.overrideWith((ref) => repository),
        dashboardDefinitionsProvider.overrideWith((ref) async => const []),
        queryDefinitionsProvider.overrideWith((ref) async => queries),
        datasetFieldMappingsProvider.overrideWith(
          (ref, dataset) async => mappings,
        ),
      ],
      child: const MaterialApp(
        home: Scaffold(body: DashboardDefinitionsPage()),
      ),
    );
  }
}

class _FakeDataCatalogRepository extends DataCatalogRepository {
  _FakeDataCatalogRepository() : super(DataCatalogClient(_NeverApiClient()));

  DashboardDefinitionDraft? createdDraft;

  @override
  Future<DashboardDefinition> createDashboardDefinition(
    DashboardDefinitionDraft draft,
  ) async {
    createdDraft = draft;
    return _dashboard;
  }

  @override
  Future<Dataset> fetchDatasetById({
    required String tenantId,
    required String datasetId,
  }) async {
    return _dataset;
  }
}

class _NeverApiClient implements ApiClient {
  @override
  Future<Response<Object?>> get(
    String path, {
    Map<String, Object?>? queryParameters,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<Response<Object?>> post(
    String path, {
    Object? data,
    Map<String, Object?>? queryParameters,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<Response<Object?>> patch(
    String path, {
    Object? data,
    Map<String, Object?>? queryParameters,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<Response<Object?>> delete(
    String path, {
    Map<String, Object?>? queryParameters,
  }) {
    throw UnimplementedError();
  }
}

const _ownerConfig = DataCatalogConfig(
  adminKey: 'dev-only-admin-key',
  tenantId: 'tenant-1',
  actorId: 'actor-1',
  actorRole: 'owner',
);

const _query = QueryDefinition(
  id: 'query-1',
  tenantId: 'tenant-1',
  datasetId: 'dataset-1',
  queryKey: 'sales_overview',
  name: 'Visao geral de vendas',
  status: 'active',
  type: 'metric',
  metricCount: 0,
  dimensionCount: 0,
  filterCount: 0,
  tags: ['sales'],
);

const _dataset = Dataset(
  id: 'dataset-1',
  tenantId: 'tenant-1',
  datasetKey: 'sales_orders',
  name: 'Pedidos de venda',
  status: 'active',
  sourceType: 'api',
  refreshMode: 'manual',
  schemaMode: 'declared',
  fieldCount: 1,
  tags: ['sales'],
);

const _mappings = [
  FieldMapping(
    id: 'mapping-1',
    tenantId: 'tenant-1',
    datasetKey: 'sales_orders',
    sourcePath: 'order.total',
    targetField: 'totalAmount',
    targetType: 'number',
    required: true,
    status: 'active',
  ),
];

const _dashboard = DashboardDefinition(
  id: 'dashboard-created',
  tenantId: 'tenant-1',
  dashboardKey: 'widget_builder_dashboard',
  name: 'Dashboard Widget Builder',
  status: 'draft',
  visibility: 'tenant',
  sectionCount: 0,
  widgetCount: 1,
  filterCount: 0,
  tags: [],
);
