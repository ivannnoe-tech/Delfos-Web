import 'dart:async';

import 'package:delfos_web/core/error/app_error.dart';
import 'package:delfos_web/features/connections/application/connection_credentials_provider.dart';
import 'package:delfos_web/features/connections/application/connections_config_provider.dart';
import 'package:delfos_web/features/connections/application/connections_providers.dart';
import 'package:delfos_web/features/connections/data/repositories/connections_repository.dart';
import 'package:delfos_web/features/connections/domain/connection.dart';
import 'package:delfos_web/features/connections/presentation/connections_page.dart';
import 'package:delfos_web/features/credentials/domain/credential.dart';
import 'package:delfos_web/shared/widgets/states/catalog_list_skeleton.dart';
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

    expect(find.byType(CatalogListSkeleton), findsOneWidget);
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

  testWidgets('shows associated credential safe details', (tester) async {
    await tester.pumpWidget(
      _TestApp(
        credentialsBuilder: (ref) async => _credentials,
        overrides: [
          connectionsConfigProvider.overrideWith((ref) => _readyConfig),
          connectionsProvider.overrideWith((ref) async => _connections),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Credencial associada'), findsWidgets);
    expect(find.text('ERP API key'), findsOneWidget);
    expect(find.text('********alue'), findsWidgets);
    expect(find.text('cred_662d4f6e7a1c2b00124f0401'), findsOneWidget);
    expect(find.text('not-a-real-secret-value'), findsNothing);
    expect(find.textContaining('apiKey'), findsNothing);
  });

  testWidgets('shows no associated credential state', (tester) async {
    await _setViewport(tester, const Size(390, 900));

    await tester.pumpWidget(
      _TestApp(
        credentialsBuilder: (ref) async => _credentials,
        overrides: [
          connectionsConfigProvider.overrideWith((ref) => _readyConfig),
          connectionsProvider.overrideWith((ref) async => _connections),
        ],
      ),
    );
    await tester.pumpAndSettle();

    final manualTitle = find.text('Planilha manual').first;
    await tester.ensureVisible(manualTitle);
    await tester.tap(manualTitle);
    await tester.pumpAndSettle();

    expect(find.text('Sem credencial associada'), findsOneWidget);
    expect(find.text('Associar credencial'), findsOneWidget);
    expect(find.text('Remover associação'), findsNothing);
  });

  testWidgets('shows credential loading empty and sanitized error states',
      (tester) async {
    final completer = Completer<List<Credential>>();

    await tester.pumpWidget(
      _TestApp(
        credentialsBuilder: (ref) => completer.future,
        overrides: [
          connectionsConfigProvider.overrideWith((ref) => _readyConfig),
          connectionsProvider.overrideWith((ref) async => _connections),
        ],
      ),
    );
    await tester.pump();
    expect(
      find.text('Carregando credenciais disponíveis'),
      findsOneWidget,
    );

    completer.complete(const <Credential>[]);
    await tester.pumpAndSettle();
    expect(
      find.text('A API de connections retorna apenas hasCredentialReference.'),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();

    await tester.pumpWidget(
      _TestApp(
        credentialsBuilder: (ref) {
          throw const AppError(
            type: AppErrorType.validation,
            message: 'Falha segura ao carregar credenciais.',
            requestId: 'cred-req-1',
            correlationId: 'cred-corr-1',
          );
        },
        overrides: [
          connectionsConfigProvider.overrideWith((ref) => _readyConfig),
          connectionsProvider.overrideWith((ref) async => _connections),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Falha segura'), findsOneWidget);
    expect(find.textContaining('cred-req-1'), findsOneWidget);
    expect(find.textContaining('cred-corr-1'), findsOneWidget);
    expect(find.text('super-secret-value'), findsNothing);
  });

  testWidgets('opens credential selector and associates safe credential',
      (tester) async {
    final repository = _FakeConnectionsRepository();

    await tester.pumpWidget(
      _TestApp(
        credentialsBuilder: (ref) async => _credentials,
        overrides: [
          connectionsConfigProvider.overrideWith((ref) => _readyConfig),
          connectionsProvider.overrideWith((ref) async => _connections),
          connectionsRepositoryProvider.overrideWith((ref) => repository),
        ],
      ),
    );
    await tester.pumpAndSettle();

    final associateButton = find.text('Associar credencial');
    await tester.ensureVisible(associateButton);
    await tester.tap(associateButton);
    await tester.pumpAndSettle();

    expect(find.text('Associar credencial'), findsWidgets);
    expect(find.text('CRM credential'), findsOneWidget);
    expect(find.text('not-a-real-secret-value'), findsNothing);

    await tester.tap(find.text('CRM credential'));
    await tester.pumpAndSettle();

    expect(repository.associatedCredentialRef, 'cred_662d4f6e7a1c2b00124f0403');
    expect(repository.removedAssociation, isFalse);
  });

  testWidgets('removes credential association declaratively', (tester) async {
    final repository = _FakeConnectionsRepository();

    await tester.pumpWidget(
      _TestApp(
        credentialsBuilder: (ref) async => _credentials,
        overrides: [
          connectionsConfigProvider.overrideWith((ref) => _readyConfig),
          connectionsProvider.overrideWith((ref) async => _connections),
          connectionsRepositoryProvider.overrideWith((ref) => repository),
        ],
      ),
    );
    await tester.pumpAndSettle();

    final removeAssociationButton = find.text('Remover associação');
    await tester.ensureVisible(removeAssociationButton);
    await tester.tap(removeAssociationButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remover'));
    await tester.pumpAndSettle();

    expect(repository.removedAssociation, isTrue);
    expect(repository.associatedCredentialRef, isNull);
  });

  testWidgets('hides association actions without role permission',
      (tester) async {
    await tester.pumpWidget(
      _TestApp(
        credentialsBuilder: (ref) async => _credentials,
        overrides: [
          connectionsConfigProvider.overrideWith((ref) => _viewerConfig),
          connectionsProvider.overrideWith((ref) async => _connections),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Credencial associada'), findsWidgets);
    expect(find.text('Nova conexão'), findsNothing);
    expect(find.text('Editar metadados'), findsNothing);
    expect(find.text('Associar credencial'), findsNothing);
    expect(find.text('Remover associação'), findsNothing);
  });

  testWidgets('keeps association read-only when contract is unsupported',
      (tester) async {
    await tester.pumpWidget(
      _TestApp(
        associationContractSupported: false,
        credentialsBuilder: (ref) async => _credentials,
        overrides: [
          connectionsConfigProvider.overrideWith((ref) => _readyConfig),
          connectionsProvider.overrideWith((ref) async => _connections),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.textContaining('contrato atual da API não permite'),
      findsWidgets,
    );
    expect(find.text('Associar credencial'), findsNothing);
    expect(find.text('Remover associação'), findsNothing);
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

    await tester.tap(find.text('Nova conexão'));
    await tester.pumpAndSettle();

    expect(find.text('Nova conexão declarativa'), findsOneWidget);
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
  actorRole: 'operator',
);

const _missingConfig = ConnectionsConfig(
  adminKey: '',
  tenantId: '',
  actorRole: '',
);

const _viewerConfig = ConnectionsConfig(
  adminKey: 'dev-only-admin-key',
  tenantId: 'tenant-1',
  actorRole: 'viewer',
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

const _credentials = [
  Credential(
    id: '662d4f6e7a1c2b00124f0401',
    credentialRef: 'cred_662d4f6e7a1c2b00124f0401',
    tenantId: 'tenant-1',
    connectionId: '662d4f6e7a1c2b00124f0201',
    type: 'api_key',
    provider: 'erp',
    name: 'ERP API key',
    status: 'active',
    maskedPreview: '********alue',
  ),
  Credential(
    id: '662d4f6e7a1c2b00124f0403',
    credentialRef: 'cred_662d4f6e7a1c2b00124f0403',
    tenantId: 'tenant-1',
    type: 'bearer_token',
    provider: 'crm',
    name: 'CRM credential',
    status: 'active',
    maskedPreview: '********crm1',
  ),
];

class _TestApp extends StatelessWidget {
  const _TestApp({
    required this.overrides,
    this.credentialsBuilder,
    this.associationContractSupported = true,
  });

  final List<Override> overrides;
  final FutureOr<List<Credential>> Function(Ref ref)? credentialsBuilder;
  final bool associationContractSupported;

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: [
        connectionCredentialsProvider.overrideWith(
          credentialsBuilder ?? (ref) async => const <Credential>[],
        ),
        connectionCredentialAssociationContractProvider.overrideWith(
          (ref) => associationContractSupported,
        ),
        ...overrides,
      ],
      child: const MaterialApp(
        home: Scaffold(
          body: ConnectionsPage(),
        ),
      ),
    );
  }
}

class _FakeConnectionsRepository implements ConnectionsRepository {
  String? associatedCredentialRef;
  bool removedAssociation = false;

  @override
  Future<Connection> associateCredential({
    required String tenantId,
    required String id,
    required String credentialRef,
  }) async {
    associatedCredentialRef = credentialRef;
    return _connections.first;
  }

  @override
  Future<Connection> removeCredentialAssociation({
    required String tenantId,
    required String id,
  }) async {
    removedAssociation = true;
    return _connections.first;
  }

  @override
  Future<Connection> createConnection(ConnectionDraft draft) {
    throw UnimplementedError();
  }

  @override
  Future<List<Connection>> fetchConnections({required String tenantId}) {
    throw UnimplementedError();
  }

  @override
  Future<Connection> updateConnection({
    required String tenantId,
    required String id,
    required ConnectionSafeUpdate update,
  }) {
    throw UnimplementedError();
  }
}
