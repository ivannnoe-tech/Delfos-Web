import 'dart:async';

import 'package:delfos_web/core/error/app_error.dart';
import 'package:delfos_web/features/data_catalog/application/data_catalog_config_provider.dart';
import 'package:delfos_web/features/runtime/domain/execution_request.dart';
import 'package:delfos_web/shared/widgets/states/catalog_list_skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'execution_requests_test_helpers.dart';

void main() {
  testWidgets('shows configuration incomplete state', (tester) async {
    await tester.pumpWidget(
      TestApp(
        overrides: [
          dataCatalogConfigProvider.overrideWith((ref) => missingConfig),
        ],
      ),
    );

    expect(find.textContaining('DELFOS_ADMIN_KEY'), findsOneWidget);
  });

  testWidgets('shows loading, empty and sanitized error states',
      (tester) async {
    final completer = Completer<List<ExecutionRequest>>();
    await tester.pumpWidget(
      TestApp(
        overrides: runtimeOverrides(
          requestsBuilder: (ref) => completer.future,
        ),
      ),
    );

    expect(find.byType(CatalogListSkeleton), findsOneWidget);
    completer.complete(const <ExecutionRequest>[]);
    await tester.pumpAndSettle();

    await tester.pumpWidget(
      TestApp(
        overrides: runtimeOverrides(
          requestsBuilder: (ref) async => const <ExecutionRequest>[],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Nenhuma solicitação encontrada'), findsOneWidget);

    await tester.pumpWidget(
      TestApp(
        overrides: runtimeOverrides(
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
      TestApp(
        overrides: runtimeOverrides(
          requestsBuilder: (ref) async => const [queryRequest, reportRequest],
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
    expect(find.textContaining('Nenhum conector será chamado'), findsWidgets);
    expect(find.textContaining('Nenhuma query será executada'), findsWidgets);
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
    final repository = FakeExecutionRequestsRepository();
    await tester.pumpWidget(
      TestApp(
        overrides: runtimeOverrides(
          repository: repository,
          requestsBuilder: (ref) async => const <ExecutionRequest>[],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await createRequest(tester, kind: 'query', referenceText: 'Query vendas');
    expect(repository.createdDrafts.last.kind, 'query');
    expect(repository.createdDrafts.last.queryDefinitionId, 'query-1');
    expect(repository.createdDrafts.last.metadata, {'domain': 'sales'});

    await createRequest(
      tester,
      kind: 'dashboard',
      referenceText: 'Dashboard comercial',
    );
    expect(repository.createdDrafts.last.kind, 'dashboard');
    expect(repository.createdDrafts.last.dashboardDefinitionId, 'dashboard-1');

    await createRequest(
      tester,
      kind: 'report',
      referenceText: 'Relatorio de vendas',
    );
    expect(repository.createdDrafts.last.kind, 'report');
    expect(repository.createdDrafts.last.reportDefinitionId, 'report-1');
  });

  testWidgets('validates required reference by kind', (tester) async {
    await tester.pumpWidget(
      TestApp(
        overrides: runtimeOverrides(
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
}
