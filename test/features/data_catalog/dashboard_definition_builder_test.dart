import 'package:delfos_web/core/error/app_error.dart';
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
  testWidgets('creates a dashboard with section and widget query readiness',
      (tester) async {
    final repository = _FakeDataCatalogRepository();

    await tester.pumpWidget(
      _TestApp(
        overrides: _overrides(
          repository: repository,
          dashboards: const [],
          queries: const [_queryWithDataset],
          mappings: _mappings,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Novo dashboard'));
    await tester.pumpAndSettle();

    expect(
      find.text('Dashboard declarativo. Preview demonstrativo.'),
      findsOneWidget,
    );

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Dashboard key'),
      'sales_dashboard_new',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nome').first,
      'Dashboard novo',
    );

    // Navigate to the Layout tab to add a section
    await tester.tap(find.widgetWithText(Tab, 'Layout'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Adicionar secao'));
    await tester.tap(find.text('Adicionar secao'));
    await tester.pumpAndSettle();

    // Navigate to the Widgets tab to add a widget
    await tester.tap(find.widgetWithText(Tab, 'Widgets'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Adicionar widget'));
    await tester.tap(find.text('Adicionar widget'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Sem queryDefinitionId').last);
    await tester.tap(find.text('Sem queryDefinitionId').last);
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Visao geral de vendas').last);
    await tester.pumpAndSettle();

    expect(find.text('Query: Visao geral de vendas'), findsOneWidget);
    expect(find.text('Dataset: Pedidos de venda'), findsOneWidget);
    expect(find.text('datasetKey: sales_orders'), findsOneWidget);
    expect(find.text('Mapeamentos encontrados: 2'), findsOneWidget);
    expect(find.text('Mapeamentos incompletos: 1'), findsOneWidget);
    expect(
      find.textContaining('Nao ha execucao real.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Criar dashboard'));
    await tester.pumpAndSettle();

    expect(repository.createdDraft, isNotNull);
    expect(repository.createdDraft!.tenantId, 'tenant-1');
    expect(repository.createdDraft!.dashboardKey, 'sales_dashboard_new');
    expect(repository.createdDraft!.name, 'Dashboard novo');
    expect(repository.createdDraft!.sections, hasLength(1));
    expect(repository.createdDraft!.widgets, hasLength(1));
    expect(
      repository.createdDraft!.widgets.first['queryDefinitionId'],
      'query-1',
    );
  });

  testWidgets('creates a widget without queryDefinitionId', (tester) async {
    final repository = _FakeDataCatalogRepository();

    await tester.pumpWidget(
      _TestApp(
        overrides: _overrides(
          repository: repository,
          dashboards: const [],
          queries: const [_queryWithDataset],
          mappings: const [],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Novo dashboard'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Dashboard key'),
      'no_query_dashboard',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nome').first,
      'Dashboard sem query',
    );

    // Navigate to the Widgets tab to add a widget
    await tester.tap(find.widgetWithText(Tab, 'Widgets'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Adicionar widget'));
    await tester.tap(find.text('Adicionar widget'));
    await tester.pumpAndSettle();

    expect(find.text('Widget sem queryDefinitionId.'), findsOneWidget);

    await tester.tap(find.text('Criar dashboard'));
    await tester.pumpAndSettle();

    expect(repository.createdDraft, isNotNull);
    expect(repository.createdDraft!.widgets, hasLength(1));
    expect(
      repository.createdDraft!.widgets.first.containsKey('queryDefinitionId'),
      isFalse,
    );
  });

  testWidgets(
      'edits an existing dashboard without rendering sensitive metadata',
      (tester) async {
    final repository = _FakeDataCatalogRepository();

    await tester.pumpWidget(
      _TestApp(
        overrides: _overrides(
          repository: repository,
          dashboards: const [_sensitiveDashboard],
          queries: const [_queryWithoutDataset],
          mappings: const [],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Abrir preview demo'), findsOneWidget);
    await tester.ensureVisible(find.text('Editar dashboard'));
    await tester.tap(find.text('Editar dashboard'));
    await tester.pumpAndSettle();

    // Check sensitive values are not rendered on the initial Identidade tab
    expect(find.textContaining('real-secret-value'), findsNothing);
    expect(find.text('apiKey'), findsNothing);
    expect(find.text('clientSecret'), findsNothing);
    expect(find.text('token'), findsNothing);

    // Navigate to the Widgets tab to check query summary
    await tester.tap(find.widgetWithText(Tab, 'Widgets'));
    await tester.pumpAndSettle();
    expect(find.textContaining('real-secret-value'), findsNothing);
    expect(find.text('Dataset: Nao resolvido'), findsOneWidget);
    expect(find.text('datasetKey: Nao disponivel'), findsOneWidget);

    // Navigate back to the Identidade tab to edit the name
    await tester.tap(find.widgetWithText(Tab, 'Identidade'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nome').first,
      'Dashboard atualizado',
    );
    await tester.tap(find.text('Salvar dashboard'));
    await tester.pumpAndSettle();

    expect(repository.updatedId, 'dashboard-1');
    expect(repository.updatedTenantId, 'tenant-1');
    expect(repository.updatedUpdate, isNotNull);
    expect(repository.updatedUpdate!.name, 'Dashboard atualizado');
    expect(repository.updatedUpdate!.metadata, {'domain': 'sales'});
    expect(repository.updatedUpdate!.settings, {'visibleInBuilder': true});
    expect(repository.updatedUpdate!.tags, ['sales']);
  });

  testWidgets('archives an existing dashboard when contract supports delete',
      (tester) async {
    final repository = _FakeDataCatalogRepository();

    await tester.pumpWidget(
      _TestApp(
        overrides: _overrides(
          repository: repository,
          dashboards: const [_dashboard],
          queries: const [_queryWithDataset],
          mappings: const [],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Arquivar dashboard'));
    await tester.tap(find.text('Arquivar dashboard'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Arquivar').last);
    await tester.pumpAndSettle();

    expect(repository.archivedTenantId, 'tenant-1');
    expect(repository.archivedId, 'dashboard-1');
  });

  testWidgets('viewer role does not see mutation actions', (tester) async {
    final repository = _FakeDataCatalogRepository();

    await tester.pumpWidget(
      _TestApp(
        overrides: _overrides(
          config: _viewerConfig,
          repository: repository,
          dashboards: const [_dashboard],
          queries: const [_queryWithDataset],
          mappings: const [],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Novo dashboard'), findsNothing);
    expect(find.text('Editar dashboard'), findsNothing);
    expect(find.text('Arquivar dashboard'), findsNothing);
    expect(
      find.textContaining('exigem DELFOS_ACTOR_ROLE=owner, admin ou operator'),
      findsOneWidget,
    );
  });

  testWidgets('shows sanitized mutation error with request identifiers',
      (tester) async {
    final repository = _FakeDataCatalogRepository(
      createError: const AppError(
        type: AppErrorType.validation,
        message: 'Revise os parametros enviados.',
        requestId: 'dash-req-1',
        correlationId: 'dash-corr-1',
      ),
    );

    await tester.pumpWidget(
      _TestApp(
        overrides: _overrides(
          repository: repository,
          dashboards: const [],
          queries: const [],
          mappings: const [],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Novo dashboard'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Dashboard key'),
      'error_dashboard',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nome').first,
      'Dashboard com erro',
    );
    await tester.tap(find.text('Criar dashboard'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Revise os parametros enviados.'),
      findsOneWidget,
    );
    expect(find.textContaining('dash-req-1'), findsOneWidget);
    expect(find.textContaining('dash-corr-1'), findsOneWidget);
    expect(find.textContaining('raw token'), findsNothing);
  });
}

List<Override> _overrides({
  DataCatalogConfig config = _ownerConfig,
  required _FakeDataCatalogRepository repository,
  required List<DashboardDefinition> dashboards,
  required List<QueryDefinition> queries,
  required List<FieldMapping> mappings,
}) {
  return [
    dataCatalogConfigProvider.overrideWith((ref) => config),
    dataCatalogRepositoryProvider.overrideWith((ref) => repository),
    dashboardDefinitionsProvider.overrideWith((ref) async => dashboards),
    queryDefinitionsProvider.overrideWith((ref) async => queries),
    datasetFieldMappingsProvider.overrideWith((ref, dataset) async => mappings),
  ];
}

class _TestApp extends StatelessWidget {
  const _TestApp({required this.overrides});

  final List<Override> overrides;

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: overrides,
      child: const MaterialApp(
        home: Scaffold(body: DashboardDefinitionsPage()),
      ),
    );
  }
}

class _FakeDataCatalogRepository extends DataCatalogRepository {
  _FakeDataCatalogRepository({this.createError})
      : super(DataCatalogClient(_NeverApiClient()));

  final Object? createError;
  DashboardDefinitionDraft? createdDraft;
  DashboardDefinitionUpdate? updatedUpdate;
  String? updatedTenantId;
  String? updatedId;
  String? archivedTenantId;
  String? archivedId;

  @override
  Future<DashboardDefinition> createDashboardDefinition(
    DashboardDefinitionDraft draft,
  ) async {
    createdDraft = draft;
    final error = createError;
    if (error != null) {
      throw error;
    }
    return _dashboard.copyWith(
      id: 'dashboard-created',
      dashboardKey: draft.dashboardKey,
      name: draft.name,
      status: draft.status,
      visibility: draft.visibility,
      sections: draft.sections,
      widgets: draft.widgets,
    );
  }

  @override
  Future<DashboardDefinition> updateDashboardDefinition({
    required String tenantId,
    required String dashboardDefinitionId,
    required DashboardDefinitionUpdate update,
  }) async {
    updatedTenantId = tenantId;
    updatedId = dashboardDefinitionId;
    updatedUpdate = update;
    return _dashboard.copyWith(
      id: dashboardDefinitionId,
      dashboardKey: update.dashboardKey ?? _dashboard.dashboardKey,
      name: update.name ?? _dashboard.name,
      status: update.status ?? _dashboard.status,
      visibility: update.visibility ?? _dashboard.visibility,
      sections: update.sections ?? _dashboard.sections,
      widgets: update.widgets ?? _dashboard.widgets,
    );
  }

  @override
  Future<void> archiveDashboardDefinition({
    required String tenantId,
    required String dashboardDefinitionId,
  }) async {
    archivedTenantId = tenantId;
    archivedId = dashboardDefinitionId;
  }

  @override
  Future<QueryDefinition> fetchQueryDefinitionById({
    required String tenantId,
    required String queryDefinitionId,
  }) async {
    if (queryDefinitionId == _queryWithoutDataset.id) {
      return _queryWithoutDataset;
    }
    return _queryWithDataset;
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

const _viewerConfig = DataCatalogConfig(
  adminKey: 'dev-only-admin-key',
  tenantId: 'tenant-1',
  actorId: 'viewer-1',
  actorRole: 'viewer',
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
  fieldCount: 2,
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
  FieldMapping(
    id: 'mapping-2',
    tenantId: 'tenant-1',
    datasetKey: 'sales_orders',
    sourcePath: 'legacy.id',
    targetField: 'legacyId',
    targetType: 'string',
    required: false,
    status: 'draft',
  ),
];

const _queryWithDataset = QueryDefinition(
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

const _queryWithoutDataset = QueryDefinition(
  id: 'query-no-dataset',
  tenantId: 'tenant-1',
  datasetId: '',
  queryKey: 'query_without_dataset',
  name: 'Query sem dataset',
  status: 'draft',
  type: 'table',
  metricCount: 0,
  dimensionCount: 0,
  filterCount: 0,
  tags: [],
);

const _dashboard = DashboardDefinition(
  id: 'dashboard-1',
  tenantId: 'tenant-1',
  dashboardKey: 'sales_dashboard',
  name: 'Dashboard de vendas',
  status: 'active',
  visibility: 'tenant',
  sectionCount: 1,
  widgetCount: 1,
  filterCount: 0,
  layout: {'type': 'grid'},
  sections: [
    {'key': 'overview', 'title': 'Visao geral', 'order': 1},
  ],
  widgets: [
    {
      'key': 'total_sales',
      'title': 'Vendas totais',
      'type': 'metric_card',
      'queryDefinitionId': 'query-1',
      'sectionKey': 'overview',
      'order': 1,
    },
  ],
  tags: ['sales'],
);

const _sensitiveDashboard = DashboardDefinition(
  id: 'dashboard-1',
  tenantId: 'tenant-1',
  dashboardKey: 'secure_dashboard',
  name: 'Dashboard seguro',
  status: 'active',
  visibility: 'tenant',
  sectionCount: 1,
  widgetCount: 1,
  filterCount: 0,
  layout: {'type': 'grid'},
  sections: [
    {'key': 'overview', 'title': 'Visao geral', 'order': 1},
  ],
  widgets: [
    {
      'key': 'secure_widget',
      'title': 'Widget seguro',
      'type': 'metric_card',
      'queryDefinitionId': 'query-no-dataset',
      'sectionKey': 'overview',
      'order': 1,
      'options': {'token': 'real-secret-value', 'showTrend': true},
    },
  ],
  tags: ['sales', 'clientSecret'],
  metadata: {'apiKey': 'real-secret-value', 'domain': 'sales'},
  settings: {'clientSecret': 'real-secret-value', 'visibleInBuilder': true},
);

extension on DashboardDefinition {
  DashboardDefinition copyWith({
    String? id,
    String? dashboardKey,
    String? name,
    String? status,
    String? visibility,
    List<Map<String, Object?>>? sections,
    List<Map<String, Object?>>? widgets,
  }) {
    return DashboardDefinition(
      id: id ?? this.id,
      tenantId: tenantId,
      dashboardKey: dashboardKey ?? this.dashboardKey,
      name: name ?? this.name,
      description: description,
      status: status ?? this.status,
      visibility: visibility ?? this.visibility,
      sectionCount: sections?.length ?? sectionCount,
      widgetCount: widgets?.length ?? widgetCount,
      filterCount: filterCount,
      layout: layout,
      sections: sections ?? this.sections,
      widgets: widgets ?? this.widgets,
      filters: filters,
      tags: tags,
      metadata: metadata,
      settings: settings,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
