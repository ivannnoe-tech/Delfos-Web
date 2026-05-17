import 'dart:async';

import 'package:delfos_web/core/error/app_error.dart';
import 'package:delfos_web/core/network/api_client.dart';
import 'package:delfos_web/features/data_catalog/application/data_catalog_config_provider.dart';
import 'package:delfos_web/features/data_catalog/application/data_catalog_providers.dart';
import 'package:delfos_web/features/data_catalog/domain/dashboard_definition.dart';
import 'package:delfos_web/features/data_catalog/domain/query_definition.dart';
import 'package:delfos_web/features/report_definitions/application/report_definitions_providers.dart';
import 'package:delfos_web/features/report_definitions/data/clients/report_definitions_client.dart';
import 'package:delfos_web/features/report_definitions/data/repositories/report_definitions_repository.dart';
import 'package:delfos_web/features/report_definitions/domain/report_definition.dart';
import 'package:delfos_web/features/report_definitions/presentation/report_definitions_page.dart';
import 'package:delfos_web/shared/widgets/states/catalog_list_skeleton.dart';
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
    final completer = Completer<List<ReportDefinition>>();
    await tester.pumpWidget(
      _TestApp(
        overrides: _overrides(
          reportsBuilder: (ref) => completer.future,
        ),
      ),
    );

    expect(find.byType(CatalogListSkeleton), findsOneWidget);
    completer.complete(const <ReportDefinition>[]);
    await tester.pumpAndSettle();

    await tester.pumpWidget(
      _TestApp(
        overrides: _overrides(
          reportsBuilder: (ref) async => const <ReportDefinition>[],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Nenhuma definição encontrada'), findsOneWidget);

    await tester.pumpWidget(
      _TestApp(
        overrides: _overrides(
          reportsBuilder: (ref) {
            throw const AppError(
              type: AppErrorType.validation,
              message: 'Revise os parametros enviados.',
              requestId: 'rep-req-1',
              correlationId: 'rep-corr-1',
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Revise os parametros'), findsOneWidget);
    expect(find.textContaining('rep-req-1'), findsOneWidget);
    expect(find.textContaining('rep-corr-1'), findsOneWidget);
    expect(find.textContaining('Exception'), findsNothing);
  });

  testWidgets('lists report definitions and renders safe declarative detail',
      (tester) async {
    await tester.pumpWidget(
      _TestApp(
        overrides: _overrides(
          reportsBuilder: (ref) async => const [_sensitiveReport],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Relatorio de vendas'), findsWidgets);
    await tester.ensureVisible(find.text('Relatorio de vendas').first);
    await tester.tap(find.text('Relatorio de vendas').first);
    await tester.pumpAndSettle();

    expect(find.textContaining('Relatório declarativo'), findsWidgets);
    expect(
      find.textContaining('PDF/Excel/CSV ainda não são gerados'),
      findsWidgets,
    );
    expect(find.textContaining('real-secret-value'), findsNothing);
    expect(find.text('apiKey'), findsNothing);
    expect(find.text('clientSecret'), findsNothing);
    expect(find.text('token'), findsNothing);
    expect(find.text('Dataset resolvivel'), findsOneWidget);
    expect(find.text('dataset-1'), findsWidgets);
  });

  testWidgets('creates report with selected query and dashboard',
      (tester) async {
    final repository = _FakeReportDefinitionsRepository();

    await tester.pumpWidget(
      _TestApp(
        overrides: _overrides(
          repository: repository,
          reportsBuilder: (ref) async => const <ReportDefinition>[],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Novo relatório'));
    await tester.pumpAndSettle();
    expect(find.text('Relatório declarativo'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Report key'),
      'sales_report_new',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nome').first,
      'Relatorio novo',
    );
    await tester.ensureVisible(find.text('Query definition opcional'));
    await tester.tap(find.text('Nenhuma referencia').first);
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Visao geral de vendas').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Dashboard definition opcional'));
    await tester.tap(find.text('Nenhuma referencia').last);
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Dashboard comercial').last);
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Query real/runtime real serão fases futuras'),
      findsWidgets,
    );

    await tester.tap(find.text('Criar relatório'));
    await tester.pumpAndSettle();

    expect(repository.createdDraft, isNotNull);
    expect(repository.createdDraft!.tenantId, 'tenant-1');
    expect(repository.createdDraft!.reportKey, 'sales_report_new');
    expect(repository.createdDraft!.queryDefinitionId, 'query-1');
    expect(repository.createdDraft!.dashboardDefinitionId, 'dashboard-1');
  });

  testWidgets('edits and archives report definition', (tester) async {
    final repository = _FakeReportDefinitionsRepository();

    await tester.pumpWidget(
      _TestApp(
        overrides: _overrides(
          repository: repository,
          reportsBuilder: (ref) async => const [_report],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Editar relatório'));
    await tester.tap(find.text('Editar relatório'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nome').first,
      'Relatorio atualizado',
    );
    await tester.ensureVisible(find.text('Salvar relatório'));
    await tester.tap(find.text('Salvar relatório'));
    await tester.pumpAndSettle();

    expect(repository.updatedTenantId, 'tenant-1');
    expect(repository.updatedId, 'report-1');
    expect(repository.updatedUpdate!.name, 'Relatorio atualizado');

    await tester.ensureVisible(find.text('Arquivar relatório'));
    await tester.tap(find.text('Arquivar relatório'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Arquivar').last);
    await tester.pumpAndSettle();

    expect(repository.archivedTenantId, 'tenant-1');
    expect(repository.archivedId, 'report-1');
  });

  testWidgets('viewer role does not see mutation actions', (tester) async {
    await tester.pumpWidget(
      _TestApp(
        overrides: _overrides(
          config: _viewerConfig,
          reportsBuilder: (ref) async => const [_report],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Novo relatório'), findsNothing);
    expect(find.text('Editar relatório'), findsNothing);
    expect(find.text('Arquivar relatório'), findsNothing);
    expect(
      find.textContaining('exigem DELFOS_ACTOR_ROLE=owner, admin ou operator'),
      findsOneWidget,
    );
  });

  testWidgets('shows sanitized mutation error with request identifiers',
      (tester) async {
    final repository = _FakeReportDefinitionsRepository(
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
          reportsBuilder: (ref) async => const <ReportDefinition>[],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Novo relatório'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Report key'),
      'error_report',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nome').first,
      'Relatorio com erro',
    );
    await tester.tap(find.text('Criar relatório'));
    await tester.pump();

    expect(
      find.textContaining('Revise os parametros enviados.'),
      findsOneWidget,
    );
    expect(find.textContaining('create-req-1'), findsOneWidget);
    expect(find.textContaining('create-corr-1'), findsOneWidget);
  });
}

List<Override> _overrides({
  DataCatalogConfig config = _ownerConfig,
  _FakeReportDefinitionsRepository? repository,
  FutureOr<List<ReportDefinition>> Function(Ref ref)? reportsBuilder,
}) {
  return [
    dataCatalogConfigProvider.overrideWith((ref) => config),
    reportDefinitionsRepositoryProvider.overrideWith(
      (ref) => repository ?? _FakeReportDefinitionsRepository(),
    ),
    reportDefinitionsProvider.overrideWith(
      reportsBuilder ?? (ref) async => const [_report],
    ),
    queryDefinitionsProvider.overrideWith((ref) async => const [_query]),
    dashboardDefinitionsProvider
        .overrideWith((ref) async => const [_dashboard]),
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
        home: Scaffold(body: ReportDefinitionsPage()),
      ),
    );
  }
}

class _FakeReportDefinitionsRepository extends ReportDefinitionsRepository {
  _FakeReportDefinitionsRepository({this.createError})
      : super(ReportDefinitionsClient(_NeverApiClient()));

  final Object? createError;
  ReportDefinitionDraft? createdDraft;
  ReportDefinitionUpdate? updatedUpdate;
  String? updatedTenantId;
  String? updatedId;
  String? archivedTenantId;
  String? archivedId;

  @override
  Future<ReportDefinition> createReportDefinition(
    ReportDefinitionDraft draft,
  ) async {
    createdDraft = draft;
    final error = createError;
    if (error != null) {
      throw error;
    }
    return _report.copyWith(
      id: 'report-created',
      reportKey: draft.reportKey,
      name: draft.name,
      status: draft.status,
      visibility: draft.visibility,
      queryDefinitionId: draft.queryDefinitionId,
      dashboardDefinitionId: draft.dashboardDefinitionId,
    );
  }

  @override
  Future<ReportDefinition> updateReportDefinition({
    required String tenantId,
    required String reportDefinitionId,
    required ReportDefinitionUpdate update,
  }) async {
    updatedTenantId = tenantId;
    updatedId = reportDefinitionId;
    updatedUpdate = update;
    return _report.copyWith(
      id: reportDefinitionId,
      reportKey: update.reportKey ?? _report.reportKey,
      name: update.name ?? _report.name,
      status: update.status ?? _report.status,
      visibility: update.visibility ?? _report.visibility,
    );
  }

  @override
  Future<void> archiveReportDefinition({
    required String tenantId,
    required String reportDefinitionId,
  }) async {
    archivedTenantId = tenantId;
    archivedId = reportDefinitionId;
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
  queryKey: 'sales_overview',
  name: 'Visao geral de vendas',
  status: 'active',
  type: 'metric',
  metricCount: 1,
  dimensionCount: 1,
  filterCount: 1,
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
  queryDefinitionId: 'query-1',
  dashboardDefinitionId: 'dashboard-1',
  sectionCount: 1,
  blockCount: 1,
  filterCount: 1,
  parameterCount: 1,
  layout: {'type': 'paged'},
  sections: [
    {'key': 'overview', 'title': 'Visao geral', 'order': 1},
  ],
  blocks: [
    {
      'key': 'summary',
      'title': 'Resumo',
      'type': 'metric',
      'queryDefinitionId': 'query-1',
    },
  ],
  filters: [
    {'key': 'period', 'label': 'Periodo', 'field': 'created_at'},
  ],
  parameters: [
    {'key': 'period', 'label': 'Periodo', 'type': 'date_range'},
  ],
  exportOptions: {
    'formats': ['pdf', 'xlsx'],
  },
  tags: ['sales'],
);

const _sensitiveReport = ReportDefinition(
  id: 'report-1',
  tenantId: 'tenant-1',
  reportKey: 'secure_report',
  name: 'Relatorio de vendas',
  status: 'active',
  visibility: 'tenant',
  queryDefinitionId: 'query-1',
  dashboardDefinitionId: 'dashboard-1',
  sectionCount: 1,
  blockCount: 1,
  filterCount: 1,
  parameterCount: 1,
  layout: {'type': 'paged', 'apiKey': 'real-secret-value'},
  sections: [
    {'key': 'overview', 'title': 'Visao geral', 'token': 'real-secret-value'},
  ],
  blocks: [
    {
      'key': 'summary',
      'title': 'Resumo',
      'type': 'metric',
      'options': {'clientSecret': 'real-secret-value', 'format': 'number'},
    },
  ],
  filters: [
    {'key': 'period', 'label': 'Periodo', 'password': 'real-secret-value'},
  ],
  parameters: [
    {'key': 'period', 'label': 'Periodo', 'secret': 'real-secret-value'},
  ],
  exportOptions: {
    'formats': ['pdf'],
    'apiKey': 'real-secret-value',
  },
  tags: ['sales', 'token'],
  metadata: {'domain': 'sales', 'password': 'real-secret-value'},
  settings: {'visible': true, 'clientSecret': 'real-secret-value'},
);

extension on ReportDefinition {
  ReportDefinition copyWith({
    String? id,
    String? reportKey,
    String? name,
    String? status,
    String? visibility,
    String? queryDefinitionId,
    String? dashboardDefinitionId,
  }) {
    return ReportDefinition(
      id: id ?? this.id,
      tenantId: tenantId,
      reportKey: reportKey ?? this.reportKey,
      name: name ?? this.name,
      description: description,
      status: status ?? this.status,
      visibility: visibility ?? this.visibility,
      queryDefinitionId: queryDefinitionId ?? this.queryDefinitionId,
      dashboardDefinitionId:
          dashboardDefinitionId ?? this.dashboardDefinitionId,
      sectionCount: sectionCount,
      blockCount: blockCount,
      filterCount: filterCount,
      parameterCount: parameterCount,
      layout: layout,
      sections: sections,
      blocks: blocks,
      filters: filters,
      parameters: parameters,
      exportOptions: exportOptions,
      tags: tags,
      metadata: metadata,
      settings: settings,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
