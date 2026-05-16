// CRUD form flow test — connections declarative create.
//
// Drives the full create flow with real widgets (open dialog, fill fields,
// submit) using fake Riverpod providers — no API, no production, no secrets.
// Complements connections_page_test.dart, which stops at "dialog opens".
//
// Note: a true on-device integration_test layer for this web-only Flutter
// project would need `flutter drive` + chromedriver. Until that infra exists,
// the CRUD form flow is covered here as a widget test that runs in
// `flutter test`.
import 'package:delfos_web/features/connections/application/connection_credentials_provider.dart';
import 'package:delfos_web/features/connections/application/connections_config_provider.dart';
import 'package:delfos_web/features/connections/application/connections_providers.dart';
import 'package:delfos_web/features/connections/data/repositories/connections_repository.dart';
import 'package:delfos_web/features/connections/domain/connection.dart';
import 'package:delfos_web/features/connections/presentation/connections_page.dart';
import 'package:delfos_web/features/credentials/domain/credential.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('creates a connection through the declarative form', (
    tester,
  ) async {
    final repository = _RecordingConnectionsRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          connectionCredentialsProvider.overrideWith(
            (ref) async => const <Credential>[],
          ),
          connectionCredentialAssociationContractProvider.overrideWith(
            (ref) => true,
          ),
          connectionsConfigProvider.overrideWith((ref) => _readyConfig),
          connectionsProvider.overrideWith((ref) async => const <Connection>[]),
          connectionsRepositoryProvider.overrideWith((ref) => repository),
        ],
        child: const MaterialApp(home: Scaffold(body: ConnectionsPage())),
      ),
    );
    await tester.pumpAndSettle();

    // Open the declarative create dialog.
    await tester.tap(find.text('Nova conexão'));
    await tester.pumpAndSettle();
    expect(find.text('Nova conexão declarativa'), findsOneWidget);

    // Fill the required declarative fields; other fields stay at defaults.
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nome'),
      'Conexão integração',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'URL base declarativa'),
      'https://erp.example.test',
    );

    // Submit the form.
    await tester.tap(find.text('Criar'));
    await tester.pumpAndSettle();

    // The repository received the declarative draft and the dialog closed.
    expect(repository.createdDraft, isNotNull);
    expect(repository.createdDraft!.name, 'Conexão integração');
    expect(repository.createdDraft!.baseUrl, 'https://erp.example.test');
    expect(repository.createdDraft!.tenantId, 'tenant-1');
    expect(find.text('Nova conexão declarativa'), findsNothing);
  });
}

const _readyConfig = ConnectionsConfig(
  adminKey: 'dev-only-admin-key',
  tenantId: 'tenant-1',
  actorRole: 'operator',
);

class _RecordingConnectionsRepository implements ConnectionsRepository {
  ConnectionDraft? createdDraft;

  @override
  Future<Connection> createConnection(ConnectionDraft draft) async {
    createdDraft = draft;
    return Connection(
      id: '662d4f6e7a1c2b00124f02ff',
      tenantId: draft.tenantId,
      name: draft.name,
      type: draft.type,
      baseUrl: draft.baseUrl,
      authType: draft.authType,
      hasCredentialReference: draft.credentialRef != null,
      allowedHeaders: draft.allowedHeaders,
      metadata: draft.metadata,
      status: draft.status,
    );
  }

  @override
  Future<List<Connection>> fetchConnections({required String tenantId}) async {
    return const <Connection>[];
  }

  @override
  Future<Connection> updateConnection({
    required String tenantId,
    required String id,
    required ConnectionSafeUpdate update,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<Connection> associateCredential({
    required String tenantId,
    required String id,
    required String credentialRef,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<Connection> removeCredentialAssociation({
    required String tenantId,
    required String id,
  }) {
    throw UnimplementedError();
  }
}
