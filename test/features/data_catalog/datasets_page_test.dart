import 'dart:async';

import 'package:delfos_web/core/error/app_error.dart';
import 'package:delfos_web/features/data_catalog/application/data_catalog_config_provider.dart';
import 'package:delfos_web/features/data_catalog/application/dataset_field_mappings_provider.dart';
import 'package:delfos_web/features/data_catalog/application/data_catalog_providers.dart';
import 'package:delfos_web/features/data_catalog/domain/dataset.dart';
import 'package:delfos_web/features/data_catalog/presentation/datasets_page.dart';
import 'package:delfos_web/features/field_mappings/domain/field_mapping.dart';
import 'package:delfos_web/shared/widgets/states/catalog_list_skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('shows loading state while datasets load', (tester) async {
    final completer = Completer<List<Dataset>>();

    await tester.pumpWidget(
      _TestApp(
        overrides: [
          dataCatalogConfigProvider.overrideWith((ref) => _readyConfig),
          datasetsProvider.overrideWith((ref) => completer.future),
        ],
      ),
    );

    expect(find.byType(CatalogListSkeleton), findsOneWidget);
  });

  testWidgets('shows empty state when dataset list is empty', (tester) async {
    await tester.pumpWidget(
      _TestApp(
        overrides: [
          dataCatalogConfigProvider.overrideWith((ref) => _readyConfig),
          datasetsProvider.overrideWith((ref) async => const <Dataset>[]),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Nenhum dataset encontrado'), findsOneWidget);
  });

  testWidgets('shows friendly error with request identifiers', (tester) async {
    await tester.pumpWidget(
      _TestApp(
        overrides: [
          dataCatalogConfigProvider.overrideWith((ref) => _readyConfig),
          datasetsProvider.overrideWith((ref) {
            throw const AppError(
              type: AppErrorType.validation,
              message: 'Revise os parâmetros enviados para a API.',
              requestId: 'req-1',
              correlationId: 'corr-1',
            );
          }),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Não foi possível carregar o catálogo'), findsOneWidget);
    expect(find.textContaining('req-1'), findsOneWidget);
    expect(find.textContaining('corr-1'), findsOneWidget);
  });

  testWidgets('shows related field mappings in dataset detail', (tester) async {
    await tester.pumpWidget(
      _TestApp(
        overrides: [
          dataCatalogConfigProvider.overrideWith((ref) => _readyConfig),
          datasetsProvider.overrideWith((ref) async => _datasets),
          datasetFieldMappingsProvider.overrideWith(
            (ref, dataset) async => _mappings,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Mapeamentos / De-Para'), findsOneWidget);
    expect(find.text('Mapeamentos incompletos'), findsOneWidget);
    expect(find.text('2 mappings'), findsOneWidget);
    expect(find.textContaining('order.total'), findsOneWidget);
    expect(find.textContaining('totalAmount'), findsOneWidget);
    expect(find.textContaining('legacy.id'), findsOneWidget);
    expect(find.textContaining('legacyId'), findsOneWidget);
    expect(find.text('real-secret-value'), findsNothing);
  });

  testWidgets('shows no mappings state for dataset without mappings',
      (tester) async {
    await tester.pumpWidget(
      _TestApp(
        overrides: [
          dataCatalogConfigProvider.overrideWith((ref) => _readyConfig),
          datasetsProvider.overrideWith((ref) async => _datasets),
          datasetFieldMappingsProvider.overrideWith(
            (ref, dataset) async => const <FieldMapping>[],
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sem mapeamentos'), findsAtLeast(1));
    expect(
      find.text('Sem mapeamentos para este dataset no contrato atual.'),
      findsOneWidget,
    );
  });

  testWidgets('omits sensitive-looking mapping field names', (tester) async {
    await tester.pumpWidget(
      _TestApp(
        overrides: [
          dataCatalogConfigProvider.overrideWith((ref) => _readyConfig),
          datasetsProvider.overrideWith((ref) async => _datasets),
          datasetFieldMappingsProvider.overrideWith(
            (ref, dataset) async => const [
              FieldMapping(
                id: 'mapping-sensitive',
                tenantId: 'tenant-1',
                datasetKey: 'sales_orders',
                sourcePath: 'customer.password',
                targetField: 'apiKey',
                targetType: 'string',
                required: false,
                status: 'active',
              ),
            ],
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('[valor omitido]'), findsOneWidget);
    expect(find.text('customer.password'), findsNothing);
    expect(find.text('apiKey'), findsNothing);
    expect(find.text('real-secret-value'), findsNothing);
  });

  testWidgets('omits sensitive dataset fields metadata and settings',
      (tester) async {
    await tester.pumpWidget(
      _TestApp(
        overrides: [
          dataCatalogConfigProvider.overrideWith((ref) => _readyConfig),
          datasetsProvider.overrideWith(
            (ref) async => const [
              Dataset(
                id: 'dataset-sensitive',
                tenantId: 'tenant-1',
                datasetKey: 'secure_dataset',
                name: 'Dataset seguro',
                status: 'active',
                sourceType: 'api',
                refreshMode: 'manual',
                schemaMode: 'declared',
                fieldCount: 2,
                fields: [
                  {
                    'key': 'customer.password',
                    'label': 'apiKey',
                    'type': 'string',
                    'required': false,
                  },
                  {
                    'key': 'order.total',
                    'label': 'Total',
                    'type': 'number',
                    'required': true,
                  },
                ],
                primaryKeyFields: ['customer.token', 'order_id'],
                metadata: {
                  'apiKey': 'real-secret-value',
                  'domain': 'sales',
                },
                settings: {
                  'clientSecret': 'real-secret-value',
                  'defaultPageSize': 50,
                },
                tags: ['sales', 'clientSecret'],
              ),
            ],
          ),
          datasetFieldMappingsProvider.overrideWith(
            (ref, dataset) async => const <FieldMapping>[],
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Dataset seguro'), findsWidgets);
    expect(find.text('order.total'), findsOneWidget);
    expect(find.text('Total'), findsOneWidget);
    expect(find.text('order_id'), findsOneWidget);
    expect(find.text('sales'), findsWidgets);
    expect(find.text('domain'), findsOneWidget);
    expect(find.text('defaultPageSize'), findsOneWidget);
    expect(find.text('customer.password'), findsNothing);
    expect(find.text('apiKey'), findsNothing);
    expect(find.text('customer.token'), findsNothing);
    expect(find.text('clientSecret'), findsNothing);
    expect(find.text('real-secret-value'), findsNothing);
  });

  testWidgets('shows sanitized mappings error with request identifiers',
      (tester) async {
    await tester.pumpWidget(
      _TestApp(
        overrides: [
          dataCatalogConfigProvider.overrideWith((ref) => _readyConfig),
          datasetsProvider.overrideWith((ref) async => _datasets),
          datasetFieldMappingsProvider.overrideWith((ref, dataset) {
            throw const AppError(
              type: AppErrorType.validation,
              message: 'Revise os parametros enviados para a API.',
              requestId: 'map-req-1',
              correlationId: 'map-corr-1',
            );
          }),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Nao foi possivel carregar os mapeamentos'),
      findsOneWidget,
    );
    expect(find.textContaining('map-req-1'), findsOneWidget);
    expect(find.textContaining('map-corr-1'), findsOneWidget);
    expect(find.text('real-secret-value'), findsNothing);
  });

  testWidgets('opens field mappings route filtered by dataset', (tester) async {
    final router = GoRouter(
      initialLocation: '/catalog/datasets',
      routes: [
        GoRoute(
          path: '/catalog/datasets',
          builder: (context, state) => const Scaffold(body: DatasetsPage()),
        ),
        GoRoute(
          path: '/catalog/field-mappings',
          builder: (context, state) => Scaffold(
            body: Text('dataset ${state.uri.queryParameters['datasetKey']}'),
          ),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dataCatalogConfigProvider.overrideWith((ref) => _readyConfig),
          datasetsProvider.overrideWith((ref) async => _datasets),
          datasetFieldMappingsProvider.overrideWith(
            (ref, dataset) async => _mappings,
          ),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Abrir De-Para'));
    await tester.tap(find.text('Abrir De-Para'));
    await tester.pumpAndSettle();

    expect(find.text('dataset sales_orders'), findsOneWidget);
  });
}

const _readyConfig = DataCatalogConfig(
  adminKey: 'dev-only-admin-key',
  tenantId: 'tenant-1',
  actorId: 'actor-1',
  actorRole: 'owner',
);

const _datasets = [
  Dataset(
    id: 'dataset-1',
    tenantId: 'tenant-1',
    connectionId: '662d4f6e7a1c2b00124f0201',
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
];

const _mappings = [
  FieldMapping(
    id: 'mapping-1',
    tenantId: 'tenant-1',
    connectionId: '662d4f6e7a1c2b00124f0201',
    datasetKey: 'sales_orders',
    sourcePath: 'order.total',
    targetField: 'totalAmount',
    targetType: 'money',
    required: true,
    transform: 'string_to_number',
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
    status: 'inactive',
  ),
];

class _TestApp extends StatelessWidget {
  const _TestApp({required this.overrides});

  final List<Override> overrides;

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: overrides,
      child: const MaterialApp(
        home: Scaffold(
          body: DatasetsPage(),
        ),
      ),
    );
  }
}
