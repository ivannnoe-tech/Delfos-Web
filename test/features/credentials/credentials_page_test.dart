import 'dart:async';

import 'package:delfos_web/core/error/app_error.dart';
import 'package:delfos_web/features/credentials/application/credentials_config_provider.dart';
import 'package:delfos_web/features/credentials/application/credentials_providers.dart';
import 'package:delfos_web/features/credentials/domain/credential.dart';
import 'package:delfos_web/features/credentials/presentation/credentials_page.dart';
import 'package:delfos_web/shared/widgets/states/catalog_list_skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows configuration incomplete state', (tester) async {
    await tester.pumpWidget(
      _TestApp(
        overrides: [
          credentialsConfigProvider.overrideWith((ref) => _missingConfig),
        ],
      ),
    );

    expect(find.textContaining('incompleta'), findsOneWidget);
    expect(find.textContaining('DELFOS_ADMIN_KEY'), findsOneWidget);
  });

  testWidgets('shows loading state while credentials load', (tester) async {
    final completer = Completer<List<Credential>>();

    await tester.pumpWidget(
      _TestApp(
        overrides: [
          credentialsConfigProvider.overrideWith((ref) => _ownerConfig),
          credentialsProvider.overrideWith((ref) => completer.future),
        ],
      ),
    );

    expect(find.byType(CatalogListSkeleton), findsOneWidget);
  });

  testWidgets('shows empty state when list is empty', (tester) async {
    await tester.pumpWidget(
      _TestApp(
        overrides: [
          credentialsConfigProvider.overrideWith((ref) => _ownerConfig),
          credentialsProvider.overrideWith((ref) async => const <Credential>[]),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Nenhuma credencial cadastrada'), findsOneWidget);
  });

  testWidgets('shows safe error with request identifiers', (tester) async {
    await tester.pumpWidget(
      _TestApp(
        overrides: [
          credentialsConfigProvider.overrideWith((ref) => _ownerConfig),
          credentialsProvider.overrideWith((ref) {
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

  testWidgets('lists, filters and opens safe credential detail',
      (tester) async {
    await _setViewport(tester, const Size(390, 900));

    await tester.pumpWidget(
      _TestApp(
        overrides: [
          credentialsConfigProvider.overrideWith((ref) => _ownerConfig),
          credentialsProvider.overrideWith((ref) async => _credentials),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('ERP API key'), findsWidgets);
    expect(find.text('Legacy revoked'), findsWidgets);
    expect(find.text('not-a-real-secret-value'), findsNothing);

    await tester.enterText(find.byType(TextField), 'legacy');
    await tester.pumpAndSettle();

    expect(find.text('ERP API key'), findsNothing);
    expect(find.text('Legacy revoked'), findsWidgets);

    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    final title = find.text('ERP API key').first;
    await tester.ensureVisible(title);
    await tester.tap(title);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Resumo seguro'));
    expect(find.text('Resumo seguro'), findsOneWidget);
    expect(find.text('********alue'), findsWidgets);
    expect(find.textContaining('conexão testada'), findsOneWidget);
    expect(find.text('not-a-real-secret-value'), findsNothing);
  });

  testWidgets('shows write-only create dialog only for owner/admin role',
      (tester) async {
    await tester.pumpWidget(
      _TestApp(
        overrides: [
          credentialsConfigProvider.overrideWith((ref) => _operatorConfig),
          credentialsProvider.overrideWith((ref) async => _credentials),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Nova credencial protegida'), findsNothing);
    expect(find.text('Nova credencial'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();

    await tester.pumpWidget(
      _TestApp(
        overrides: [
          credentialsConfigProvider.overrideWith((ref) => _ownerConfig),
          credentialsProvider.overrideWith((ref) async => _credentials),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Nova credencial'));
    await tester.pumpAndSettle();

    expect(find.text('Nova credencial protegida'), findsOneWidget);
    expect(find.text('Segredo write-only'), findsOneWidget);
    expect(find.textContaining('Nunca sera exibido'), findsOneWidget);
  });

  testWidgets('shows rotate and revoke actions only when supported',
      (tester) async {
    await tester.pumpWidget(
      _TestApp(
        overrides: [
          credentialsConfigProvider.overrideWith((ref) => _ownerConfig),
          credentialsProvider.overrideWith((ref) async => _credentials),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Nova credencial'),
          )
          .onPressed,
      isNotNull,
    );
    expect(find.text('Rotacionar'), findsOneWidget);
    expect(find.text('Revogar'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();

    await tester.pumpWidget(
      _TestApp(
        overrides: [
          credentialsConfigProvider.overrideWith((ref) => _operatorConfig),
          credentialsProvider.overrideWith((ref) async => _credentials),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Rotacionar'), findsNothing);
    expect(find.text('Revogar'), findsNothing);
    expect(find.text('Rotacionar segredo'), findsNothing);
  });
}

Future<void> _setViewport(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

const _ownerConfig = CredentialsConfig(
  adminKey: 'dev-only-admin-key',
  tenantId: 'tenant-1',
  actorRole: 'owner',
);

const _operatorConfig = CredentialsConfig(
  adminKey: 'dev-only-admin-key',
  tenantId: 'tenant-1',
  actorRole: 'operator',
);

const _missingConfig = CredentialsConfig(
  adminKey: '',
  tenantId: '',
  actorRole: '',
);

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
    createdAt: '2026-04-26T12:00:00.000Z',
    updatedAt: '2026-04-26T12:00:00.000Z',
  ),
  Credential(
    id: '662d4f6e7a1c2b00124f0402',
    credentialRef: 'cred_662d4f6e7a1c2b00124f0402',
    tenantId: 'tenant-1',
    type: 'bearer_token',
    provider: 'legacy',
    name: 'Legacy revoked',
    status: 'revoked',
    maskedPreview: null,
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
          body: CredentialsPage(),
        ),
      ),
    );
  }
}
