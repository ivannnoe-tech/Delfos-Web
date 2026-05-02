import 'dart:async';

import 'package:delfos_web/core/error/app_error.dart';
import 'package:delfos_web/core/network/api_client.dart';
import 'package:delfos_web/features/data_catalog/application/data_catalog_config_provider.dart';
import 'package:delfos_web/features/data_catalog/application/data_catalog_providers.dart';
import 'package:delfos_web/features/data_catalog/domain/dashboard_definition.dart';
import 'package:delfos_web/features/data_catalog/domain/query_definition.dart';
import 'package:delfos_web/features/report_definitions/application/report_definitions_providers.dart';
import 'package:delfos_web/features/report_definitions/domain/report_definition.dart';
import 'package:delfos_web/features/runtime/application/runtime_providers.dart';
import 'package:delfos_web/features/runtime/data/clients/execution_requests_client.dart';
import 'package:delfos_web/features/runtime/data/repositories/execution_requests_repository.dart';
import 'package:delfos_web/features/runtime/domain/execution_request.dart';
import 'package:delfos_web/features/runtime/presentation/execution_requests_page.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows configuration incomplete state', (tester) async {
    await tester.pumpWidget(
      _TestApp(
        overrides: [
          dataCatalogConfigProvider.overrideWith((ref) => _missingConfig),
        ],
      ),
    );

    expect(find.textContaining('DELFOS_ADMIN_KEY'), findsOneWidget);
  });

  testWidgets('shows loading, empty and sanitized error states',
      (tester) async {
    final completer = Completer<List<ExecutionRequest>>();
    await tester.pumpWidget(
      _TestApp(
        overrides: _overrides(
          requestsBuilder: (ref) => completer.future,
        ),
      ),
    );

    expect(find.text('Carregando solicitações de execução'), findsOneWidget);
    completer.complete(const <ExecutionRequest>[]);
    await tester.pumpAndSettle();

    await tester.pumpWidget(
      _TestApp(
        overrides: _overrides(
          requestsBuilder: (ref) async => const <ExecutionRequest>[],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Nenhuma solicitação encontrada'), findsOneWidget);

    await tester.pumpWidget(
      _TestApp(
        overrides: _overrides(
          requestsBuilder: (ref) {
            throw const AppError(
              type: AppErrorType.validation,
              message: 'Revise os parametros enviados.',
              requestId: 'runtime-req-1',
              correlationId: 'runtime-corr-1',
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Revise os parametros'), findsOneWidget);
    expect(find.textContaining('runtime-req-1'), findsOneWidget);
    expect(find.textContaining('runtime-corr-1'), findsOneWidget);
    expect(find.textContaining('Exception'), findsNothing);
  });

  testWidgets('lists, filters and renders safe detail', (tester) async {
    await tester.pumpWidget(
      _TestApp(
        overrides: _overrides(
          requestsBuilder: (ref) async => const [_queryRequest, _reportRequest],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('exec_req_query'), findsWidgets);
    expect(find.text('exec_req_report'), findsWidgets);

    await tester.enterText(find.byType(TextField).first, 'report-1');
    await tester.pumpAndSettle();

    expect(find.text('exec_req_report'), findsWidgets);
    expect(find.text('exec_req_query'), findsNothing);

    await tester.ensureVisible(find.text('exec_req_report').first);
    await tester.tap(find.text('exec_req_report').first);
    await tester.pumpAndSettle();

    expect(find.text('Solicitação declarativa'), findsWidgets);
    expect(find.textContaining('Runtime real será fase futura'), findsWidgets);
    expect(find.textContaining('Nenhuma query será executada'), findsWidgets);
    expect(find.textContaining('Nenhum conector será chamado'), findsWidgets);
    expect(
      find.textContaining('Nenhum PDF/Excel/CSV será gerado'),
      findsWidgets,
    );
    expect(find.text('Relatorio de vendas'), findsWidgets);
    expect(find.text('password'), findsNothing);
    expect(find.text('real-secret-value'), findsNothing);
  });

  testWidgets('creates query, dashboard and report requests', (tester) async {
    final repository = _FakeExecutionRequestsRepository();
    await tester.pumpWidget(
      _TestApp(
        overrides: _overrides(
          repository: repository,
          requestsBuilder: (ref) async => const <ExecutionRequest>[],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await _createRequest(tester, kind: 'query', referenceText: 'Query vendas');
    expect(repository.createdDrafts.last.kind, 'query');
    expect(repository.createdDrafts.last.queryDefinitionId, 'query-1');
    expect(repository.createdDrafts.last.metadata, {'domain': 'sales'});

    await _createRequest(
      tester,
      kind: 'dashboard',
      referenceText: 'Dashboard comercial',
    );
    expect(repository.createdDrafts.last.kind, 'dashboard');
    expect(repository.createdDrafts.last.dashboardDefinitionId, 'dashboard-1');

    await _createRequest(
      tester,
      kind: 'report',
      referenceText: 'Relatorio de vendas',
    );
    expect(repository.createdDrafts.last.kind, 'report');
    expect(repository.createdDrafts.last.reportDefinitionId, 'report-1');
  });

  testWidgets('validates required reference by kind', (tester) async {
    await tester.pumpWidget(
      _TestApp(
        overrides: _overrides(
          requestsBuilder: (ref) async => const <ExecutionRequest>[],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Nova solicitação'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Criar solicitação'));
    await tester.pumpAndSettle();

    expect(
      find.text('Selecione a referência obrigatória para este kind.'),
      findsWidgets,
    );
  });

  testWidgets('viewer does not see create action', (tester) async {
    await tester.pumpWidget(
      _TestApp(
        overrides: _overrides(
          config: _viewerConfig,
          requestsBuilder: (ref) async => const [_queryRequest],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Nova solicitação'), findsNothing);
    expect(
      find.textContaining('exige DELFOS_ACTOR_ROLE=owner, admin ou operator'),
      findsWidgets,
    );
  });

  testWidgets('shows sanitized mutation error with request identifiers',
      (tester) async {
    final repository = _FakeExecutionRequestsRepository(
      createError: const AppError(
        type: AppErrorType.validation,
        message: 'Revise os parametros enviados.',
        requestId: 'create-req-1',
        correlationId: 'create-corr-1',
      ),
    );
    await tester.pumpWidget(
      _TestApp(
        overrides: _overrides(
          repository: repository,
          requestsBuilder: (ref) async => const <ExecutionRequest>[],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await _createRequest(tester, kind: 'query', referenceText: 'Query vendas');
    expect(
      find.textContaining('Revise os parametros enviados.'),
      findsOneWidget,
    );
    expect(find.textContaining('create-req-1'), findsOneWidget);
    expect(find.textContaining('create-corr-1'), findsOneWidget);
  });
}

Future<void> _createRequest(
  WidgetTester tester, {
  required String kind,
  required String referenceText,
}) async {
  await tester.tap(find.text('Nova solicitação'));
  await tester.pumpAndSettle();

  if (kind != 'query') {
    await tester.tap(find.text('query').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(kind).last);
    await tester.pumpAndSettle();
  }

  await tester.tap(find.text('Selecione uma referência'));
  await tester.pumpAndSettle();
  await tester.tap(find.textContaining(referenceText).last);
  await tester.pumpAndSettle();
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Metadata segura JSON opcional'),
    '{"domain":"sales","token":"real-secret-value"}',
  );
  await tester.tap(find.text('Criar solicitação'));
  await tester.pumpAndSettle();
}

List<Override> _overrides({
  DataCatalogConfig config = _ownerConfig,
  _FakeExecutionRequestsRepository? repository,
  FutureOr<List<ExecutionRequest>> Function(Ref ref)? requestsBuilder,
}) {
  return [
    dataCatalogConfigProvider.overrideWith((ref) => config),
    executionRequestsRepositoryProvider.overrideWith(
      (ref) => repository ?? _FakeExecutionRequestsRepository(),
    ),
    executionRequestsProvider.overrideWith(
      requestsBuilder ?? (ref) async => const [_queryRequest],
    ),
    queryDefinitionsProvider.overrideWith((ref) async => const [_query]),
    dashboardDefinitionsProvider
        .overrideWith((ref) async => const [_dashboard]),
    reportDefinitionsProvider.overrideWith((ref) async => const [_report]),
  ];
}

class _TestApp extends StatelessWidget {
  const _TestApp({required this.overrides});

  final List<Override> overrides;

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      key: UniqueKey(),
      overrides: overrides,
      child: const MaterialApp(
        home: Scaffold(body: ExecutionRequestsPage()),
      ),
    );
  }
}

class _FakeExecutionRequestsRepository extends ExecutionRequestsRepository {
  _FakeExecutionRequestsRepository({this.createError})
      : super(ExecutionRequestsClient(_NeverApiClient()));

  final Object? createError;
  final createdDrafts = <ExecutionRequestDraft>[];

  @override
  Future<ExecutionRequest> fetchExecutionRequestById({
    required String tenantId,
    required String executionRequestId,
  }) async {
    return switch (executionRequestId) {
      'exec-report' => _reportRequest,
      _ => _queryRequest,
    };
  }

  @override
  Future<ExecutionRequest> createExecutionRequest(
    ExecutionRequestDraft draft,
  ) async {
    createdDrafts.add(draft);
    final error = createError;
    if (error != null) {
      throw error;
    }
    return _queryRequest.copyWith(
      id: 'exec-created-${createdDrafts.length}',
      requestKey: 'exec_req_created_${createdDrafts.length}',
      kind: draft.kind,
      mode: draft.mode,
      queryDefinitionId: draft.queryDefinitionId,
      dashboardDefinitionId: draft.dashboardDefinitionId,
      reportDefinitionId: draft.reportDefinitionId,
      metadata: draft.metadata,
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

const _missingConfig = DataCatalogConfig(
  adminKey: '',
  tenantId: '',
  actorId: '',
  actorRole: '',
);

const _query = QueryDefinition(
  id: 'query-1',
  tenantId: 'tenant-1',
  datasetId: 'dataset-1',
  queryKey: 'sales_query',
  name: 'Query vendas',
  status: 'active',
  type: 'metric',
  metricCount: 1,
  dimensionCount: 1,
  filterCount: 0,
  tags: ['sales'],
);

const _dashboard = DashboardDefinition(
  id: 'dashboard-1',
  tenantId: 'tenant-1',
  dashboardKey: 'sales_dashboard',
  name: 'Dashboard comercial',
  status: 'active',
  visibility: 'tenant',
  sectionCount: 1,
  widgetCount: 1,
  filterCount: 0,
  tags: ['sales'],
);

const _report = ReportDefinition(
  id: 'report-1',
  tenantId: 'tenant-1',
  reportKey: 'sales_report',
  name: 'Relatorio de vendas',
  status: 'active',
  visibility: 'tenant',
  sectionCount: 1,
  blockCount: 1,
  filterCount: 0,
  parameterCount: 0,
  tags: ['sales'],
);

const _queryRequest = ExecutionRequest(
  id: 'exec-query',
  tenantId: 'tenant-1',
  requestKey: 'exec_req_query',
  kind: 'query',
  status: 'accepted',
  mode: 'future_runtime',
  queryDefinitionId: 'query-1',
  requestedByActorId: 'operator-1',
  requestedByRole: 'operator',
  reason: 'runtime_foundation_only',
  message: 'Runtime foundation request accepted.',
  metadata: {'domain': 'sales'},
);

const _reportRequest = ExecutionRequest(
  id: 'exec-report',
  tenantId: 'tenant-1',
  requestKey: 'exec_req_report',
  kind: 'report',
  status: 'accepted',
  mode: 'dry_run',
  reportDefinitionId: 'report-1',
  requestedByActorId: 'operator-1',
  requestedByRole: 'operator',
  reason: 'runtime_foundation_only',
  metadata: {
    'domain': 'sales',
    'password': 'real-secret-value',
  },
);

extension on ExecutionRequest {
  ExecutionRequest copyWith({
    String? id,
    String? requestKey,
    String? kind,
    String? mode,
    String? queryDefinitionId,
    String? dashboardDefinitionId,
    String? reportDefinitionId,
    Map<String, Object?>? metadata,
  }) {
    return ExecutionRequest(
      id: id ?? this.id,
      tenantId: tenantId,
      requestKey: requestKey ?? this.requestKey,
      kind: kind ?? this.kind,
      status: status,
      mode: mode ?? this.mode,
      queryDefinitionId: queryDefinitionId,
      dashboardDefinitionId: dashboardDefinitionId,
      reportDefinitionId: reportDefinitionId,
      connectionId: connectionId,
      datasetId: datasetId,
      requestedByActorId: requestedByActorId,
      requestedByRole: requestedByRole,
      reason: reason,
      message: message,
      metadata: metadata ?? this.metadata,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
