import 'dart:async';

import 'package:delfos_web/core/error/app_error.dart';
import 'package:delfos_web/features/field_mappings/application/field_mappings_config_provider.dart';
import 'package:delfos_web/features/field_mappings/application/field_mappings_providers.dart';
import 'package:delfos_web/features/field_mappings/data/repositories/field_mappings_repository.dart';
import 'package:delfos_web/features/field_mappings/domain/field_mapping.dart';
import 'package:delfos_web/features/field_mappings/presentation/field_mappings_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('shows configuration incomplete state', (tester) async {
    await tester.pumpWidget(
      _TestApp(
        overrides: [
          fieldMappingsConfigProvider.overrideWith((ref) => _missingConfig),
        ],
      ),
    );

    expect(find.textContaining('incompleta'), findsOneWidget);
    expect(find.textContaining('DELFOS_ADMIN_KEY'), findsOneWidget);
  });

  testWidgets('shows loading state while mappings load', (tester) async {
    final completer = Completer<List<FieldMapping>>();

    await tester.pumpWidget(
      _TestApp(
        overrides: [
          fieldMappingsConfigProvider.overrideWith((ref) => _operatorConfig),
          fieldMappingsProvider.overrideWith((ref) => completer.future),
        ],
      ),
    );

    expect(find.text('Carregando mapeamentos'), findsOneWidget);
  });

  testWidgets('shows empty state when list is empty', (tester) async {
    await tester.pumpWidget(
      _TestApp(
        overrides: [
          fieldMappingsConfigProvider.overrideWith((ref) => _operatorConfig),
          fieldMappingsProvider.overrideWith(
            (ref) async => const <FieldMapping>[],
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Nenhum mapeamento cadastrado'), findsOneWidget);
  });

  testWidgets('shows safe error with request identifiers', (tester) async {
    await tester.pumpWidget(
      _TestApp(
        overrides: [
          fieldMappingsConfigProvider.overrideWith((ref) => _operatorConfig),
          fieldMappingsProvider.overrideWith((ref) {
            throw const AppError(
              type: AppErrorType.validation,
              message: 'Revise os parametros enviados para a API.',
              requestId: 'req-map-1',
              correlationId: 'corr-map-1',
            );
          }),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('carregar'), findsOneWidget);
    expect(find.textContaining('req-map-1'), findsOneWidget);
    expect(find.textContaining('corr-map-1'), findsOneWidget);
  });

  testWidgets('lists, filters and opens safe mapping detail', (tester) async {
    await _setViewport(tester, const Size(390, 900));

    await tester.pumpWidget(
      _TestApp(
        overrides: [
          fieldMappingsConfigProvider.overrideWith((ref) => _operatorConfig),
          fieldMappingsProvider.overrideWith((ref) async => _mappings),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('order.total'), findsWidgets);
    expect(find.textContaining('legacy.id'), findsWidgets);
    expect(find.text('customer.password'), findsNothing);
    expect(find.text('apiKey'), findsNothing);
    expect(find.text('real-secret-value'), findsNothing);

    await tester.enterText(find.byType(TextField), 'legacy');
    await tester.pumpAndSettle();

    expect(find.textContaining('order.total'), findsNothing);
    expect(find.textContaining('legacy.id'), findsWidgets);

    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    final title = find.textContaining('order.total').first;
    await tester.ensureVisible(title);
    await tester.tap(title);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Resumo seguro'));
    expect(find.text('Resumo seguro'), findsOneWidget);
    expect(find.textContaining('Mapeamento declarativo'), findsWidgets);
    expect(find.textContaining('Discovery real de schema'), findsOneWidget);
    expect(find.text('real-secret-value'), findsNothing);
  });

  testWidgets('applies datasetKey route filter when present', (tester) async {
    final router = GoRouter(
      initialLocation: '/catalog/field-mappings?datasetKey=orders',
      routes: [
        GoRoute(
          path: '/catalog/field-mappings',
          builder: (context, state) => const Scaffold(
            body: FieldMappingsPage(),
          ),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          fieldMappingsConfigProvider.overrideWith((ref) => _operatorConfig),
          fieldMappingsProvider.overrideWith((ref) async => _mappings),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('order.total'), findsWidgets);
    expect(find.textContaining('legacy.id'), findsNothing);
  });

  testWidgets('opens declarative create and edit dialogs when supported',
      (tester) async {
    final repository = _FakeFieldMappingsRepository();

    await tester.pumpWidget(
      _TestApp(
        overrides: [
          fieldMappingsConfigProvider.overrideWith((ref) => _operatorConfig),
          fieldMappingsProvider.overrideWith((ref) async => _mappings),
          fieldMappingsRepositoryProvider.overrideWith((ref) => repository),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Novo mapeamento'));
    await tester.pumpAndSettle();

    expect(find.text('Novo De-Para declarativo'), findsOneWidget);
    expect(find.textContaining('Discovery e validacao real'), findsOneWidget);
    expect(find.text('Campo/caminho de origem'), findsOneWidget);

    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Editar'));
    await tester.tap(find.text('Editar'));
    await tester.pumpAndSettle();

    expect(find.text('Editar De-Para declarativo'), findsOneWidget);
    expect(find.text('order.total'), findsWidgets);
    expect(find.text('totalAmount'), findsWidgets);
  });

  testWidgets('hides mutation actions without role permission', (tester) async {
    await tester.pumpWidget(
      _TestApp(
        overrides: [
          fieldMappingsConfigProvider.overrideWith((ref) => _viewerConfig),
          fieldMappingsProvider.overrideWith((ref) async => _mappings),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<ElevatedButton>(
            find.widgetWithText(ElevatedButton, 'Novo mapeamento'),
          )
          .onPressed,
      isNull,
    );
    expect(find.text('Editar'), findsNothing);
    expect(find.text('Desativar'), findsNothing);
  });

  testWidgets('keeps actions blocked when mutation contract is unsupported',
      (tester) async {
    await tester.pumpWidget(
      _TestApp(
        mutationContractSupported: false,
        overrides: [
          fieldMappingsConfigProvider.overrideWith((ref) => _operatorConfig),
          fieldMappingsProvider.overrideWith((ref) async => _mappings),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Contrato atual da API nao permite'),
      findsOneWidget,
    );
    expect(
      tester
          .widget<ElevatedButton>(
            find.widgetWithText(ElevatedButton, 'Novo mapeamento'),
          )
          .onPressed,
      isNull,
    );
    expect(find.text('Editar'), findsNothing);
  });

  testWidgets('deactivates mapping through supported contract', (tester) async {
    final repository = _FakeFieldMappingsRepository();

    await tester.pumpWidget(
      _TestApp(
        overrides: [
          fieldMappingsConfigProvider.overrideWith((ref) => _operatorConfig),
          fieldMappingsProvider.overrideWith((ref) async => _mappings),
          fieldMappingsRepositoryProvider.overrideWith((ref) => repository),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Desativar'));
    await tester.tap(find.text('Desativar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Desativar').last);
    await tester.pumpAndSettle();

    expect(repository.deactivatedId, _mappings.first.id);
  });
}

Future<void> _setViewport(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

const _operatorConfig = FieldMappingsConfig(
  adminKey: 'dev-only-admin-key',
  tenantId: 'tenant-1',
  actorRole: 'operator',
);

const _viewerConfig = FieldMappingsConfig(
  adminKey: 'dev-only-admin-key',
  tenantId: 'tenant-1',
  actorRole: 'viewer',
);

const _missingConfig = FieldMappingsConfig(
  adminKey: '',
  tenantId: '',
  actorRole: '',
);

const _mappings = [
  FieldMapping(
    id: '662d4f6e7a1c2b00124f0501',
    tenantId: 'tenant-1',
    connectionId: '662d4f6e7a1c2b00124f0201',
    datasetKey: 'orders',
    sourcePath: 'order.total',
    targetField: 'totalAmount',
    targetType: 'money',
    required: true,
    transform: 'string_to_number',
    status: 'active',
    createdAt: '2026-05-01T00:00:00.000Z',
    updatedAt: '2026-05-01T00:00:00.000Z',
  ),
  FieldMapping(
    id: '662d4f6e7a1c2b00124f0502',
    tenantId: 'tenant-1',
    datasetKey: 'legacy',
    sourcePath: 'legacy.id',
    targetField: 'legacyId',
    targetType: 'string',
    required: false,
    status: 'inactive',
  ),
  FieldMapping(
    id: '662d4f6e7a1c2b00124f0503',
    tenantId: 'tenant-1',
    datasetKey: 'customers',
    sourcePath: 'customer.password',
    targetField: 'apiKey',
    targetType: 'string',
    required: false,
    status: 'active',
  ),
];

class _TestApp extends StatelessWidget {
  const _TestApp({
    required this.overrides,
    this.mutationContractSupported = true,
  });

  final List<Override> overrides;
  final bool mutationContractSupported;

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: [
        fieldMappingsMutationContractProvider.overrideWith(
          (ref) => mutationContractSupported,
        ),
        ...overrides,
      ],
      child: const MaterialApp(
        home: Scaffold(
          body: FieldMappingsPage(),
        ),
      ),
    );
  }
}

class _FakeFieldMappingsRepository implements FieldMappingsRepository {
  String? deactivatedId;

  @override
  Future<FieldMapping> createFieldMapping(FieldMappingDraft draft) async {
    return _mappings.first;
  }

  @override
  Future<FieldMapping> deactivateFieldMapping({
    required String tenantId,
    required String id,
  }) async {
    deactivatedId = id;
    return _mappings.first;
  }

  @override
  Future<List<FieldMapping>> fetchFieldMappings({
    required String tenantId,
    String? datasetKey,
  }) async {
    return _mappings;
  }

  @override
  Future<FieldMapping> updateFieldMapping({
    required String tenantId,
    required String id,
    required FieldMappingUpdate update,
  }) async {
    return _mappings.first;
  }
}
