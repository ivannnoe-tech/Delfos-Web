import 'package:delfos_web/core/error/app_error.dart';
import 'package:delfos_web/core/network/api_client.dart';
import 'package:delfos_web/features/data_catalog/application/data_catalog_config_provider.dart';
import 'package:delfos_web/features/data_catalog/application/data_catalog_providers.dart';
import 'package:delfos_web/features/data_catalog/application/dataset_field_mappings_provider.dart';
import 'package:delfos_web/features/data_catalog/data/clients/data_catalog_client.dart';
import 'package:delfos_web/features/data_catalog/data/repositories/data_catalog_repository.dart';
import 'package:delfos_web/features/data_catalog/domain/dataset.dart';
import 'package:delfos_web/features/data_catalog/domain/query_definition.dart';
import 'package:delfos_web/features/data_catalog/presentation/query_definitions_page.dart';
import 'package:delfos_web/features/field_mappings/domain/field_mapping.dart';
import 'package:delfos_web/features/data_catalog/presentation/widgets/query_definition_form_drawer.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('creates a query definition with selected dataset readiness',
      (tester) async {
    final repository = _FakeDataCatalogRepository();

    await tester.pumpWidget(
      _TestApp(
        overrides: _overrides(
          repository: repository,
          queries: const [],
          mappings: _mappings,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Nova query'));
    await tester.pumpAndSettle();

    expect(
      find.text('Query declarativa. Preview demonstrativo.'),
      findsOneWidget,
    );
    expect(find.text('datasetKey: sales_orders'), findsOneWidget);
    expect(find.text('Mapeamentos encontrados: 2'), findsOneWidget);
    expect(find.text('Mapeamentos incompletos: 1'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Query key'),
      'new_sales_query',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nome'),
      'Nova query de vendas',
    );
    await tester.tap(find.text('Criar query'));
    await tester.pumpAndSettle();

    expect(repository.createdDraft, isNotNull);
    expect(repository.createdDraft!.tenantId, 'tenant-1');
    expect(repository.createdDraft!.datasetId, 'dataset-1');
    expect(repository.createdDraft!.queryKey, 'new_sales_query');
    expect(repository.createdDraft!.name, 'Nova query de vendas');
  });

  testWidgets('edits an existing query without rendering sensitive metadata',
      (tester) async {
    final repository = _FakeDataCatalogRepository();

    await tester.pumpWidget(
      _TestApp(
        overrides: _overrides(
          repository: repository,
          queries: [_queryWithSensitiveValues],
          mappings: const [],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Editar query'));
    await tester.tap(find.text('Editar query'));
    await tester.pumpAndSettle();

    expect(find.textContaining('real-secret-value'), findsNothing);
    expect(find.text('apiKey'), findsNothing);
    expect(find.text('clientSecret'), findsNothing);
    expect(find.text('customer.password'), findsNothing);
    expect(find.text('Mapeamentos encontrados: 0'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nome'),
      'Query atualizada',
    );
    await tester.tap(find.text('Salvar query'));
    await tester.pumpAndSettle();

    expect(repository.updatedId, 'query-1');
    expect(repository.updatedTenantId, 'tenant-1');
    expect(repository.updatedUpdate, isNotNull);
    expect(repository.updatedUpdate!.name, 'Query atualizada');
    expect(repository.updatedUpdate!.metadata, {'domain': 'sales'});
    expect(repository.updatedUpdate!.settings, {'pageSize': 50});
    expect(repository.updatedUpdate!.tags, ['sales']);
  });

  testWidgets('shows neutral state when dataset cannot be resolved in form',
      (tester) async {
    final repository = _FakeDataCatalogRepository();

    await tester.pumpWidget(
      _TestApp(
        overrides: _overrides(
          repository: repository,
          queries: [_queryWithMissingDataset],
          mappings: const [],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Editar query'));
    await tester.tap(find.text('Editar query'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Dataset nao resolvido: dataset-missing'),
      findsOneWidget,
    );
    expect(
      find.text('Dataset ainda nao resolvido no contrato carregado.'),
      findsOneWidget,
    );
  });

  testWidgets('viewer role does not see mutation actions', (tester) async {
    final repository = _FakeDataCatalogRepository();

    await tester.pumpWidget(
      _TestApp(
        overrides: _overrides(
          config: _viewerConfig,
          repository: repository,
          queries: const [_query],
          mappings: const [],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Nova query'), findsNothing);
    expect(find.text('Editar query'), findsNothing);
    expect(find.text('Arquivar query'), findsNothing);
    expect(
      find.textContaining('exigem DELFOS_ACTOR_ROLE=owner, admin ou operator'),
      findsOneWidget,
    );
  });

  testWidgets('opens the builder modal shell and closes it without saving',
      (tester) async {
    final repository = _FakeDataCatalogRepository();

    await tester.pumpWidget(
      _TestApp(
        overrides: _overrides(
          repository: repository,
          queries: const [],
          mappings: const [],
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Open the declarative builder from the catalog screen.
    await tester.tap(find.text('Nova query'));
    await tester.pumpAndSettle();

    // The modal shell carries a title and the primary builder actions.
    expect(find.byType(QueryDefinitionFormDrawer), findsOneWidget);
    expect(find.text('Nova query declarativa'), findsOneWidget);
    expect(find.text('Criar query'), findsOneWidget);
    expect(find.text('Cancelar'), findsOneWidget);

    // Closing via the header X dismisses the modal — no draft is persisted.
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.byType(QueryDefinitionFormDrawer), findsNothing);

    // Re-open then close via Cancel: the catalog screen stays functional.
    await tester.tap(find.text('Nova query'));
    await tester.pumpAndSettle();
    expect(find.byType(QueryDefinitionFormDrawer), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(find.byType(QueryDefinitionFormDrawer), findsNothing);
    expect(find.text('Nova query'), findsOneWidget);
    // Open/close only — no declarative draft was ever submitted.
    expect(repository.createdDraft, isNull);
  });

  testWidgets('shows sanitized mutation error with request identifiers',
      (tester) async {
    final repository = _FakeDataCatalogRepository(
      createError: const AppError(
        type: AppErrorType.validation,
        message: 'Revise os parametros enviados.',
        requestId: 'query-req-1',
        correlationId: 'query-corr-1',
      ),
    );

    await tester.pumpWidget(
      _TestApp(
        overrides: _overrides(
          repository: repository,
          queries: const [],
          mappings: const [],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Nova query'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Query key'),
      'new_sales_query',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nome'),
      'Nova query de vendas',
    );
    await tester.tap(find.text('Criar query'));
    await tester.pump();
    // Let the floating DelfosToast finish its entry animation.
    await tester.pump(const Duration(milliseconds: 400));

    // The mutation failure surfaces as a DelfosToast (standardized feedback).
    expect(find.byType(SnackBar), findsOneWidget);
    expect(
      find.textContaining('Revise os parametros enviados.'),
      findsOneWidget,
    );
    expect(find.textContaining('query-req-1'), findsOneWidget);
    expect(find.textContaining('query-corr-1'), findsOneWidget);

    // The feedback must never carry a secret value or transport marker.
    for (final forbidden in _forbiddenFeedbackPatterns) {
      expect(
        find.textContaining(forbidden),
        findsNothing,
        reason: 'feedback toast must not expose "$forbidden"',
      );
    }

    // The toast carries an accessible, dismissable close affordance.
    final closeButton = tester.widget<IconButton>(
      find.ancestor(
        of: find.byIcon(Icons.close),
        matching: find.byType(IconButton),
      ),
    );
    expect(closeButton.tooltip, 'Fechar');
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsNothing);
  });
}

/// Forbidden secret values / transport markers that a feedback toast must
/// never render — mirrors the E2E `FORBIDDEN_PATTERNS` intent.
const _forbiddenFeedbackPatterns = <String>[
  'admin-key',
  'DELFOS_ADMIN_KEY',
  'x-delfos-admin-key',
  'Bearer ',
  'password',
  'secret',
  'mongodb://',
  'sqlserver://',
  'decrypted',
  'raw token',
];

List<Override> _overrides({
  DataCatalogConfig config = _ownerConfig,
  required _FakeDataCatalogRepository repository,
  required List<QueryDefinition> queries,
  required List<FieldMapping> mappings,
}) {
  return [
    dataCatalogConfigProvider.overrideWith((ref) => config),
    dataCatalogRepositoryProvider.overrideWith((ref) => repository),
    queryDefinitionsProvider.overrideWith((ref) async => queries),
    datasetsProvider.overrideWith((ref) async => const [_dataset]),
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
        home: Scaffold(body: QueryDefinitionsPage()),
      ),
    );
  }
}

class _FakeDataCatalogRepository extends DataCatalogRepository {
  _FakeDataCatalogRepository({this.createError})
      : super(DataCatalogClient(_NeverApiClient()));

  final Object? createError;
  QueryDefinitionDraft? createdDraft;
  QueryDefinitionUpdate? updatedUpdate;
  String? updatedTenantId;
  String? updatedId;

  @override
  Future<QueryDefinition> createQueryDefinition(
    QueryDefinitionDraft draft,
  ) async {
    createdDraft = draft;
    final error = createError;
    if (error != null) {
      throw error;
    }
    return _query.copyWith(
      id: 'query-created',
      datasetId: draft.datasetId,
      queryKey: draft.queryKey,
      name: draft.name,
      status: draft.status,
      type: draft.type,
    );
  }

  @override
  Future<QueryDefinition> updateQueryDefinition({
    required String tenantId,
    required String queryDefinitionId,
    required QueryDefinitionUpdate update,
  }) async {
    updatedTenantId = tenantId;
    updatedId = queryDefinitionId;
    updatedUpdate = update;
    return _query.copyWith(
      id: queryDefinitionId,
      datasetId: update.datasetId ?? _query.datasetId,
      queryKey: update.queryKey ?? _query.queryKey,
      name: update.name ?? _query.name,
      status: update.status ?? _query.status,
      type: update.type ?? _query.type,
    );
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

const _queryWithMissingDataset = QueryDefinition(
  id: 'query-1',
  tenantId: 'tenant-1',
  datasetId: 'dataset-missing',
  queryKey: 'missing_dataset_query',
  name: 'Query sem dataset resolvido',
  status: 'draft',
  type: 'table',
  metricCount: 0,
  dimensionCount: 0,
  filterCount: 0,
  tags: [],
);

const _queryWithSensitiveValues = QueryDefinition(
  id: 'query-1',
  tenantId: 'tenant-1',
  datasetId: 'dataset-1',
  queryKey: 'sales_secure',
  name: 'Query segura',
  status: 'active',
  type: 'metric',
  metricCount: 1,
  dimensionCount: 0,
  filterCount: 0,
  metrics: [
    {
      'key': 'total',
      'label': 'Total',
      'field': 'customer.password',
      'aggregation': 'sum',
    },
  ],
  tags: ['sales', 'clientSecret'],
  metadata: {
    'apiKey': 'real-secret-value',
    'domain': 'sales',
  },
  settings: {
    'clientSecret': 'real-secret-value',
    'pageSize': 50,
  },
);

extension on QueryDefinition {
  QueryDefinition copyWith({
    String? id,
    String? datasetId,
    String? queryKey,
    String? name,
    String? status,
    String? type,
  }) {
    return QueryDefinition(
      id: id ?? this.id,
      tenantId: tenantId,
      datasetId: datasetId ?? this.datasetId,
      queryKey: queryKey ?? this.queryKey,
      name: name ?? this.name,
      description: description,
      status: status ?? this.status,
      type: type ?? this.type,
      metricCount: metricCount,
      dimensionCount: dimensionCount,
      filterCount: filterCount,
      metrics: metrics,
      dimensions: dimensions,
      filters: filters,
      sorts: sorts,
      defaultLimit: defaultLimit,
      timeField: timeField,
      allowedGranularities: allowedGranularities,
      tags: tags,
      metadata: metadata,
      settings: settings,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
