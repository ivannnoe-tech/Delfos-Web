import 'dart:async';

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
import 'package:delfos_web/features/runtime/domain/execution_request_demo_execute.dart';
import 'package:delfos_web/features/runtime/domain/execution_request_dry_run.dart';
import 'package:delfos_web/features/runtime/domain/execution_request_event.dart';
import 'package:delfos_web/features/runtime/presentation/execution_requests_page.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> createRequest(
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

Future<void> createEvent(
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

List<Override> runtimeOverrides({
  DataCatalogConfig config = ownerConfig,
  FakeExecutionRequestsRepository? repository,
  FutureOr<List<ExecutionRequest>> Function(Ref ref)? requestsBuilder,
}) {
  return [
    dataCatalogConfigProvider.overrideWith((ref) => config),
    executionRequestsRepositoryProvider.overrideWith(
      (ref) => repository ?? FakeExecutionRequestsRepository(),
    ),
    executionRequestsProvider.overrideWith(
      requestsBuilder ?? (ref) async => const [queryRequest],
    ),
    queryDefinitionsProvider.overrideWith((ref) async => const [_query]),
    dashboardDefinitionsProvider
        .overrideWith((ref) async => const [_dashboard]),
    reportDefinitionsProvider.overrideWith((ref) async => const [_report]),
  ];
}

class TestApp extends StatelessWidget {
  const TestApp({super.key, required this.overrides});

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

class FakeExecutionRequestsRepository extends ExecutionRequestsRepository {
  FakeExecutionRequestsRepository({
    this.createError,
    this.eventsError,
    this.eventsFuture,
    this.dryRunError,
    this.dryRunFuture,
    this.dryRunResult = readyDryRunResult,
    this.demoExecuteError,
    this.demoExecuteFuture,
    this.demoExecuteResult = completedDemoResult,
  }) : super(ExecutionRequestsClient(_NeverApiClient()));

  final Object? createError;
  final Object? eventsError;
  final Future<List<ExecutionRequestEvent>>? eventsFuture;
  final Object? dryRunError;
  final Future<ExecutionRequestDryRunResult>? dryRunFuture;
  final ExecutionRequestDryRunResult dryRunResult;
  final Object? demoExecuteError;
  final Future<ExecutionRequestDemoExecuteResult>? demoExecuteFuture;
  final ExecutionRequestDemoExecuteResult demoExecuteResult;
  final createdDrafts = <ExecutionRequestDraft>[];
  final createdEvents = <ExecutionRequestEventDraft>[];
  final events = <ExecutionRequestEvent>[_acceptedEvent];
  int fetchDetailCalls = 0;
  int listEventsCalls = 0;
  int dryRunCalls = 0;
  int demoExecuteCalls = 0;

  @override
  Future<ExecutionRequest> fetchExecutionRequestById({
    required String tenantId,
    required String executionRequestId,
  }) async {
    fetchDetailCalls += 1;
    return switch (executionRequestId) {
      'exec-report' => reportRequest,
      _ => queryRequest,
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
    return queryRequest.copyWith(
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
    listEventsCalls += 1;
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
      requestKey: queryRequest.requestKey,
      eventType: draft.eventType,
      previousStatus: queryRequest.status,
      nextStatus: draft.nextStatus ?? queryRequest.status,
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

  @override
  Future<ExecutionRequestDryRunResult> dryRunExecutionRequest({
    required String tenantId,
    required String executionRequestId,
  }) async {
    dryRunCalls += 1;
    final future = dryRunFuture;
    if (future != null) {
      return future;
    }
    final error = dryRunError;
    if (error != null) {
      throw error;
    }
    events.insert(
      0,
      _acceptedEvent.copyWith(
        id: 'event-dry-run-$dryRunCalls',
        eventType: dryRunResult.ready == false ? 'blocked' : 'accepted',
        previousStatus: queryRequest.status,
        nextStatus: dryRunResult.recommendedStatus,
        message: dryRunResult.message,
        reason: dryRunResult.reason,
      ),
    );
    return dryRunResult;
  }

  @override
  Future<ExecutionRequestDemoExecuteResult> demoExecuteExecutionRequest({
    required String tenantId,
    required String executionRequestId,
  }) async {
    demoExecuteCalls += 1;
    final future = demoExecuteFuture;
    if (future != null) {
      return future;
    }
    final error = demoExecuteError;
    if (error != null) {
      throw error;
    }
    events.insert(
      0,
      _acceptedEvent.copyWith(
        id: 'event-demo-$demoExecuteCalls',
        eventType:
            demoExecuteResult.ready == false ? 'blocked' : 'completed_demo',
        previousStatus: queryRequest.status,
        nextStatus: demoExecuteResult.status,
        message: demoExecuteResult.message,
        reason: demoExecuteResult.reason,
      ),
    );
    return demoExecuteResult;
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

const ownerConfig = DataCatalogConfig(
  adminKey: 'dev-only-admin-key',
  tenantId: 'tenant-1',
  actorId: 'actor-1',
  actorRole: 'owner',
);

const viewerConfig = DataCatalogConfig(
  adminKey: 'dev-only-admin-key',
  tenantId: 'tenant-1',
  actorId: 'viewer-1',
  actorRole: 'viewer',
);

const adminConfig = DataCatalogConfig(
  adminKey: 'dev-only-admin-key',
  tenantId: 'tenant-1',
  actorId: 'admin-1',
  actorRole: 'admin',
);

const operatorConfig = DataCatalogConfig(
  adminKey: 'dev-only-admin-key',
  tenantId: 'tenant-1',
  actorId: 'operator-1',
  actorRole: 'operator',
);

const missingConfig = DataCatalogConfig(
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

const queryRequest = ExecutionRequest(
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

const readyDryRunResult = ExecutionRequestDryRunResult(
  executionRequestId: 'exec-query',
  requestKey: 'exec_req_query',
  kind: 'query',
  recommendedStatus: 'accepted',
  ready: true,
  checks: [
    ExecutionRequestReadinessItem(
      code: 'query_definition_found',
      message: 'Query definition exists for this tenant.',
      target: 'executionRequest.queryDefinitionId',
    ),
  ],
  warnings: [],
  blockers: [],
  mode: 'dry_run',
  message:
      'Dry-run readiness checked declarative contracts only. No real runtime execution was started.',
  reason: 'dry_run_readiness_checked',
);

const blockedDryRunResult = ExecutionRequestDryRunResult(
  executionRequestId: 'exec-query',
  requestKey: 'exec_req_query',
  kind: 'query',
  recommendedStatus: 'blocked',
  ready: false,
  checks: [
    ExecutionRequestReadinessItem(
      code: 'query_definition_found',
      message: 'Query definition exists for this tenant.',
      target: 'executionRequest.queryDefinitionId',
    ),
  ],
  warnings: [
    ExecutionRequestReadinessItem(
      code: 'token_warning',
      message: 'real-secret-value',
      target: 'metadata.apiKey',
    ),
  ],
  blockers: [
    ExecutionRequestReadinessItem(
      code: 'dataset_missing',
      message: 'Dataset reference is missing.',
      target: 'executionRequest.datasetId',
    ),
  ],
  mode: 'dry_run',
  message:
      'Dry-run readiness checked declarative contracts only. No real runtime execution was started.',
  reason: 'dry_run_readiness_checked',
);

const completedDemoResult = ExecutionRequestDemoExecuteResult(
  executionRequestId: 'exec-query',
  requestKey: 'exec_req_query',
  kind: 'query',
  status: 'completed_demo',
  mode: 'demo',
  generatedAt: '2026-05-02T12:00:00.000Z',
  ready: true,
  summary: 'Demo execution completed with fictitious data only.',
  checksCount: 6,
  warningsCount: 0,
  blockersCount: 0,
  demoResult: ExecutionRequestDemoResult(
    query: ExecutionRequestDemoQueryResult(
      sampleRows: [
        {'period': 'Jan demo', 'total_demo_value': 125000},
      ],
      sampleMetrics: [
        ExecutionRequestDemoMetric(
          key: 'demo_total_value',
          label: 'Demo total value',
          value: 125000,
          unit: 'demo_currency',
        ),
      ],
    ),
  ),
  message: 'Demo runtime executor foundation generated a safe demo result.',
  reason: 'demo_runtime_executor_foundation',
);

const blockedDemoResult = ExecutionRequestDemoExecuteResult(
  executionRequestId: 'exec-query',
  requestKey: 'exec_req_query',
  kind: 'query',
  status: 'blocked',
  mode: 'demo',
  generatedAt: '2026-05-02T12:00:00.000Z',
  ready: false,
  summary: 'Demo execution blocked by declarative readiness.',
  checksCount: 2,
  warningsCount: 1,
  blockersCount: 1,
  message: 'Demo runtime executor foundation found readiness blockers.',
  reason: 'demo_runtime_executor_foundation',
);

const sensitiveDemoResult = ExecutionRequestDemoExecuteResult(
  executionRequestId: 'exec-query',
  requestKey: 'exec_req_query',
  kind: 'query',
  status: 'completed_demo',
  mode: 'demo',
  generatedAt: '2026-05-02T12:00:00.000Z',
  ready: true,
  summary: 'Demo execution completed with fictitious data only.',
  checksCount: 6,
  warningsCount: 0,
  blockersCount: 0,
  demoResult: ExecutionRequestDemoResult(
    query: ExecutionRequestDemoQueryResult(
      sampleRows: [
        {
          'period': 'Jan demo',
          'total_demo_value': 125000,
          'apiKey': 'real-secret-value',
        },
      ],
      sampleMetrics: [
        ExecutionRequestDemoMetric(
          key: 'token_metric',
          label: 'real-secret-value',
          value: 1,
        ),
      ],
    ),
  ),
  message: 'Demo runtime executor foundation generated a safe demo result.',
  reason: 'demo_runtime_executor_foundation',
);

const reportRequest = ExecutionRequest(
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

extension on ExecutionRequestEvent {
  ExecutionRequestEvent copyWith({
    String? id,
    String? eventType,
    String? previousStatus,
    String? nextStatus,
    String? message,
    String? reason,
  }) {
    return ExecutionRequestEvent(
      id: id ?? this.id,
      tenantId: tenantId,
      executionRequestId: executionRequestId,
      requestKey: requestKey,
      eventType: eventType ?? this.eventType,
      previousStatus: previousStatus ?? this.previousStatus,
      nextStatus: nextStatus ?? this.nextStatus,
      message: message ?? this.message,
      reason: reason ?? this.reason,
      actorId: actorId,
      actorRole: actorRole,
      metadata: metadata,
      createdAt: createdAt,
    );
  }
}
