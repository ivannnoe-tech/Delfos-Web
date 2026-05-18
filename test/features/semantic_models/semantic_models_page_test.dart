import 'dart:async';

import 'package:delfos_web/features/data_catalog/application/data_catalog_config_provider.dart';
import 'package:delfos_web/features/semantic_models/application/semantic_models_providers.dart';
import 'package:delfos_web/features/semantic_models/domain/semantic_model.dart';
import 'package:delfos_web/features/semantic_models/presentation/semantic_models_page.dart';
import 'package:delfos_web/shared/widgets/states/catalog_list_skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows loading skeleton while semantic models load',
      (tester) async {
    final completer = Completer<List<SemanticModel>>();

    await tester.pumpWidget(
      _TestApp(
        overrides: [
          dataCatalogConfigProvider.overrideWith((ref) => _readyConfig),
          semanticModelsProvider.overrideWith((ref) => completer.future),
        ],
      ),
    );

    expect(find.byType(CatalogListSkeleton), findsOneWidget);
  });

  testWidgets('shows empty state when there are no semantic models',
      (tester) async {
    await tester.pumpWidget(
      _TestApp(
        overrides: [
          dataCatalogConfigProvider.overrideWith((ref) => _readyConfig),
          semanticModelsProvider
              .overrideWith((ref) async => const <SemanticModel>[]),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Nenhum modelo semântico encontrado'),
      findsOneWidget,
    );
  });

  testWidgets('lists semantic models with declarative metadata',
      (tester) async {
    await tester.pumpWidget(
      _TestApp(
        overrides: [
          dataCatalogConfigProvider.overrideWith((ref) => _readyConfig),
          semanticModelsProvider.overrideWith((ref) async => [_model]),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Modelo semântico comercial'), findsWidgets);
  });

  testWidgets('shows configuration state when admin key is missing',
      (tester) async {
    await tester.pumpWidget(
      _TestApp(
        overrides: [
          dataCatalogConfigProvider.overrideWith((ref) => _missingConfig),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('DELFOS_ADMIN_KEY'), findsOneWidget);
  });
}

class _TestApp extends StatelessWidget {
  const _TestApp({required this.overrides});

  final List<Override> overrides;

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: overrides,
      child: const MaterialApp(
        home: Scaffold(body: SemanticModelsPage()),
      ),
    );
  }
}

const _readyConfig = DataCatalogConfig(
  adminKey: 'admin-key',
  tenantId: 'tenant-1',
  actorId: 'actor-1',
  actorRole: 'owner',
);

const _missingConfig = DataCatalogConfig(
  adminKey: '',
  tenantId: '',
  actorId: 'actor-1',
  actorRole: 'owner',
);

const _model = SemanticModel(
  id: 'model-1',
  tenantId: 'tenant-1',
  modelKey: 'comercial_semantico',
  name: 'Modelo semântico comercial',
  status: 'verified',
  datasetKeys: ['sales_orders_demo'],
  tags: ['comercial'],
  measures: [],
  dimensions: [],
  glossaryTerms: [],
  quality: {},
  metadata: {},
  settings: {},
  description: 'Agrupamento semântico declarativo.',
);
