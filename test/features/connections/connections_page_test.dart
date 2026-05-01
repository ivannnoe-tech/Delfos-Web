import 'dart:async';

import 'package:delfos_web/core/error/app_error.dart';
import 'package:delfos_web/features/connections/application/connections_config_provider.dart';
import 'package:delfos_web/features/connections/application/connections_providers.dart';
import 'package:delfos_web/features/connections/domain/connection.dart';
import 'package:delfos_web/features/connections/presentation/connections_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows configuration incomplete state', (tester) async {
    await tester.pumpWidget(
      _TestApp(
        overrides: [
          connectionsConfigProvider.overrideWith((ref) => _missingConfig),
        ],
      ),
    );

    expect(find.textContaining('incompleta'), findsOneWidget);
    expect(find.textContaining('DELFOS_ADMIN_KEY'), findsOneWidget);
  });

  testWidgets('shows loading state while connections load', (tester) async {
    final completer = Completer<List<Connection>>();

    await tester.pumpWidget(
      _TestApp(
        overrides: [
          connectionsConfigProvider.overrideWith((ref) => _readyConfig),
          connectionsProvider.overrideWith((ref) => completer.future),
        ],
      ),
    );

    expect(find.text('Carregando fontes de dados'), findsOneWidget);
  });

  testWidgets('shows empty state when list is empty', (tester) async {
    await tester.pumpWidget(
      _TestApp(
        overrides: [
          connectionsConfigProvider.overrideWith((ref) => _readyConfig),
          connectionsProvider.overrideWith((ref) async => const <Connection>[]),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Nenhuma fonte cadastrada'), findsOneWidget);
  });

  testWidgets('shows safe error with request identifiers', (tester) async {
    await tester.pumpWidget(
      _TestApp(
        overrides: [
          connectionsConfigProvider.overrideWith((ref) => _readyConfig),
          connectionsProvider.overrideWith((ref) {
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

    expect(find.textContaining('carregar'), findsOneWidget);
    expect(find.textContaining('req-1'), findsOneWidget);
    expect(find.textContaining('corr-1'), findsOneWidget);
  });

  testWidgets('lists, filters and opens connection detail safely',
      (tester) async {
    await _setViewport(tester, const Size(390, 900));

    await tester.pumpWidget(
      _TestApp(
        overrides: [
          connectionsConfigProvider.overrideWith((ref) => _readyConfig),
          connectionsProvider.overrideWith((ref) async => _connections),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('ERP principal'), findsWidgets);
    expect(find.text('Planilha manual'), findsWidgets);

    await tester.enterText(find.byType(TextField), 'manual');
    await tester.pumpAndSettle();

    expect(find.text('ERP principal'), findsNothing);
    expect(find.text('Planilha manual'), findsWidgets);

    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    final erpTitle = find.text('ERP principal').first;
    await tester.ensureVisible(erpTitle);
    await tester.tap(erpTitle);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Resumo seguro'));
    expect(find.text('Resumo seguro'), findsOneWidget);
    expect(find.textContaining('Connection declarativa'), findsOneWidget);
    expect(find.text('super-secret-value'), findsNothing);
    expect(find.textContaining('api_key=super-secret-value'), findsNothing);
  });

  testWidgets('opens controlled declarative create dialog', (tester) async {
    await tester.pumpWidget(
      _TestApp(
        overrides: [
          connectionsConfigProvider.overrideWith((ref) => _readyConfig),
          connectionsProvider.overrideWith((ref) async => _connections),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Nova conexao'));
    await tester.pumpAndSettle();

    expect(find.text('Nova conexao declarativa'), findsOneWidget);
    expect(find.text('URL base declarativa'), findsOneWidget);
    expect(
      find.textContaining('Nenhum teste real sera executado'),
      findsOneWidget,
    );
    expect(find.textContaining('senha'), findsNothing);
  });
}

Future<void> _setViewport(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

const _readyConfig = ConnectionsConfig(
  adminKey: 'dev-only-admin-key',
  tenantId: 'tenant-1',
);

const _missingConfig = ConnectionsConfig(
  adminKey: '',
  tenantId: '',
);

const _connections = [
  Connection(
    id: '662d4f6e7a1c2b00124f0201',
    tenantId: 'tenant-1',
    name: 'ERP principal',
    type: 'customer_api',
    baseUrl:
        'https://user:pass@erp.example.test/api?api_key=super-secret-value',
    authType: 'api_key_header',
    hasCredentialReference: true,
    allowedHeaders: ['x-client-id'],
    metadata: {
      'provider': 'erp',
      'environment': 'sandbox',
      'secret': 'super-secret-value',
      'description': 'Fonte declarativa do ERP',
    },
    status: 'draft',
    updatedAt: '2026-04-30T00:00:00.000Z',
  ),
  Connection(
    id: '662d4f6e7a1c2b00124f0202',
    tenantId: 'tenant-1',
    name: 'Planilha manual',
    type: 'customer_api',
    baseUrl: 'https://files.example.test',
    authType: 'none',
    hasCredentialReference: false,
    allowedHeaders: [],
    metadata: {
      'provider': 'manual',
      'environment': 'dev',
    },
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
          body: ConnectionsPage(),
        ),
      ),
    );
  }
}
