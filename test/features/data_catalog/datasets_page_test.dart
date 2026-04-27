import 'dart:async';

import 'package:delfos_web/core/error/app_error.dart';
import 'package:delfos_web/features/data_catalog/application/data_catalog_config_provider.dart';
import 'package:delfos_web/features/data_catalog/application/data_catalog_providers.dart';
import 'package:delfos_web/features/data_catalog/domain/dataset.dart';
import 'package:delfos_web/features/data_catalog/presentation/datasets_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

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

    expect(find.text('Carregando datasets'), findsOneWidget);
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
              message: 'Revise os parametros enviados para a API.',
              requestId: 'req-1',
              correlationId: 'corr-1',
            );
          }),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Nao foi possivel carregar o catalogo'), findsOneWidget);
    expect(find.textContaining('req-1'), findsOneWidget);
    expect(find.textContaining('corr-1'), findsOneWidget);
  });
}

const _readyConfig = DataCatalogConfig(
  adminKey: 'dev-only-admin-key',
  tenantId: 'tenant-1',
  actorId: 'actor-1',
  actorRole: 'owner',
);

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
