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
import 'package:delfos_web/features/runtime/domain/execution_request_event.dart';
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
    expect(find.text('Timeline foundation'), findsWidgets);
    expect(find.text('Evento administrativo'), findsWidgets);
    expect(find.text('Nao executa runtime real'), findsWidgets);
    expect(find.textContaining('Nenhum conector sera chamado'), findsWidgets);
    expect(find.textContaining('Nenhuma query sera executada'), findsWidgets);
    expect(find.text('accepted'), findsWidgets);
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
    expect(find.text('Registrar evento'), findsNothing);
    expect(
      find.textContaining('exige DELFOS_ACTOR_ROLE=owner, admin ou operator'),
      findsWidgets,
    );
  });

  testWidgets('shows timeline loading, empty and sanitized error states',
      (tester) async {
    final eventsCompleter = Completer<List<ExecutionRequestEvent>>();
    await tester.pumpWidget(
      _TestApp(
        overrides: _overrides(
          repository: _FakeExecutionRequestsRepository(
            eventsFuture: eventsCompleter.future,
          ),
          requestsBuilder: (ref) async => const [_queryRequest],
        ),
      ),
    );

    await tester.pump();
    expect(find.text('Carregando timeline foundation'), findsOneWidget);
    eventsCompleter.complete(const <ExecutionRequestEvent>[]);
    await tester.pumpAndSettle();
    expect(find.text('Nenhum evento encontrado'), findsOneWidget);

    await tester.pumpWidget(
      _TestApp(
        overrides: _overrides(
          repository: _FakeExecutionRequestsRepository(
            eventsError: const AppError(
              type: AppErrorType.validation,
              message: 'Erro sanitizado de eventos.',
              requestId: 'events-req-1',
              correlationId: 'events-corr-1',
            ),
          ),
          requestsBuilder: (ref) async => const [_queryRequest],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Erro sanitizado de eventos.'), findsOneWidget);
    expect(find.textContaining('events-req-1'), findsOneWidget);
    expect(find.textContaining('events-corr-1'), findsOneWidget);
    expect(find.textContaining('Exception'), findsNothing);
  });

  testWidgets('creates note_added and refreshes timeline', (tester) async {
    final repository = _FakeExecutionRequestsRepository();
    await tester.pumpWidget(
      _TestApp(
        overrides: _overrides(
          repository: repository,
          requestsBuilder: (ref) async => const [_queryRequest],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Registrar evento'));
    await tester.tap(find.text('Registrar evento'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Message segura opcional'),
      'Administrative note.',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Metadata sanitizada JSON opcional'),
      '{"origin":"admin_console","apiKey":"real-secret-value"}',
    );
    await tester.tap(find.text('Registrar evento').last);
    await tester.pumpAndSettle();

    expect(repository.createdEvents.last.eventType, 'note_added');
    expect(repository.createdEvents.last.nextStatus, isNull);
    expect(repository.createdEvents.last.metadata, {'origin': 'admin_console'});
    expect(find.text('note_added'), findsOneWidget);
    expect(find.text('Administrative note.'), findsOneWidget);
    expect(find.text('apiKey'), findsNothing);
    expect(find.text('real-secret-value'), findsNothing);
  });

  testWidgets('creates status_changed with nextStatus and status event types',
      (tester) async {
    final repository = _FakeExecutionRequestsRepository();
    await tester.pumpWidget(
      _TestApp(
        overrides: _overrides(
          repository: repository,
          requestsBuilder: (ref) async => const [_queryRequest],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await _createEvent(
      tester,
      eventType: 'status_changed',
      nextStatus: 'blocked',
    );
    expect(repository.createdEvents.last.eventType, 'status_changed');
    expect(repository.createdEvents.last.nextStatus, 'blocked');

    for (final type in [
      'blocked',
      'failed',
      'completed_demo',
      'not_supported',
    ]) {
      await _createEvent(tester, eventType: type);
      expect(repository.createdEvents.last.eventType, type);
    }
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

Future<void> _createEvent(
  WidgetTester tester, {
  required String eventType,
  String? nextStatus,
}) async {
  await tester.ensureVisible(find.text('Registrar evento'));
  await tester.tap(find.text('Registrar evento'));
  await tester.pumpAndSettle();

  await tester.tap(find.text('note_added').last);
  await tester.pumpAndSettle();
  await tester.tap(find.text(eventType).last);
  await tester.pumpAndSettle();

  if (nextStatus != null) {
    await tester.tap(find.text('Next status'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(nextStatus).last);
    await tester.pumpAndSettle();
  }

  await tester.tap(find.text('Registrar evento').last);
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
  _FakeExecutionRequestsRepository({
    this.createError,
    this.eventsError,
    this.eventsFuture,
  }) : super(ExecutionRequestsClient(_NeverApiClient()));

  final Object? createError;
  final Object? eventsError;
  final Future<List<ExecutionRequestEvent>>? eventsFuture;
  final createdDrafts = <ExecutionRequestDraft>[];
  final createdEvents = <ExecutionRequestEventDraft>[];
  final events = <ExecutionRequestEvent>[_acceptedEvent];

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

  @override
  Future<List<ExecutionRequestEvent>> listExecutionRequestEvents({
    required String tenantId,
    required String executionRequestId,
    String? eventType,
  }) async {
    final future = eventsFuture;
    if (future != null) {
      return future;
    }
    final error = eventsError;
    if (error != null) {
      throw error;
    }
    return events
        .where((event) => eventType == null || event.eventType == eventType)
        .toList(growable: false);
  }

  @override
  Future<ExecutionRequestEvent> createExecutionRequestEvent({
    required String executionRequestId,
    required ExecutionRequestEventDraft draft,
  }) async {
    createdEvents.add(draft);
    final event = ExecutionRequestEvent(
      id: 'event-created-${createdEvents.length}',
      tenantId: draft.tenantId,
      executionRequestId: executionRequestId,
      requestKey: _queryRequest.requestKey,
      eventType: draft.eventType,
      previousStatus: _queryRequest.status,
      nextStatus: draft.nextStatus ?? _queryRequest.status,
      message: draft.message,
      reason: draft.reason,
      actorId: 'actor-1',
      actorRole: 'owner',
      metadata: draft.metadata,
      createdAt: '2026-05-02T12:10:00.000Z',
    );
    events.insert(0, event);
    return event;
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

const _acceptedEvent = ExecutionRequestEvent(
  id: 'event-accepted',
  tenantId: 'tenant-1',
  executionRequestId: 'exec-query',
  requestKey: 'exec_req_query',
  eventType: 'accepted',
  nextStatus: 'accepted',
  message: 'Runtime foundation request accepted.',
  reason: 'runtime_foundation_only',
  actorId: 'operator-1',
  actorRole: 'operator',
  metadata: {'origin': 'admin_console'},
  createdAt: '2026-05-02T12:00:00.000Z',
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
