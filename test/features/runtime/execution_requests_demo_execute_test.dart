import 'dart:async';

import 'package:delfos_web/core/error/app_error.dart';
import 'package:delfos_web/features/runtime/domain/execution_request_demo_execute.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'execution_requests_test_helpers.dart';

void main() {
  testWidgets('shows demo execute action for owner, admin and operator only',
      (tester) async {
    for (final config in [ownerConfig, adminConfig, operatorConfig]) {
      await tester.pumpWidget(
        TestApp(
          overrides: runtimeOverrides(
            config: config,
            requestsBuilder: (ref) async => const [queryRequest],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Executar demo controlado'), findsOneWidget);
    }

    await tester.pumpWidget(
      TestApp(
        overrides: runtimeOverrides(
          config: viewerConfig,
          requestsBuilder: (ref) async => const [queryRequest],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Executar demo controlado'), findsNothing);
  });

  testWidgets('shows local loading and completed demo result', (tester) async {
    final completer = Completer<ExecutionRequestDemoExecuteResult>();
    final repository = FakeExecutionRequestsRepository(
      demoExecuteFuture: completer.future,
    );
    await tester.pumpWidget(
      TestApp(
        overrides: runtimeOverrides(
          repository: repository,
          requestsBuilder: (ref) async => const [queryRequest],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Executar demo controlado'));
    await tester.tap(find.text('Executar demo controlado'));
    await tester.pump();

    expect(repository.demoExecuteCalls, 1);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete(completedDemoResult);
    await tester.pumpAndSettle();

    expect(find.text('Resultado da execução demo controlada'), findsOneWidget);
    expect(find.text('completed_demo'), findsWidgets);
    expect(find.text('mode=demo'), findsOneWidget);
    expect(find.text('ready=true'), findsWidgets);
    expect(find.text('demoResult.query'), findsOneWidget);
    expect(find.text('Jan demo'), findsOneWidget);
    expect(find.textContaining('demo_total_value'), findsOneWidget);
  });

  testWidgets('shows blocked demo result without demoResult', (tester) async {
    final repository = FakeExecutionRequestsRepository(
      demoExecuteResult: blockedDemoResult,
    );
    await tester.pumpWidget(
      TestApp(
        overrides: runtimeOverrides(
          repository: repository,
          requestsBuilder: (ref) async => const [queryRequest],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Executar demo controlado'));
    await tester.tap(find.text('Executar demo controlado'));
    await tester.pumpAndSettle();

    expect(find.text('blocked'), findsWidgets);
    expect(find.text('ready=false'), findsOneWidget);
    expect(find.text('blockersCount=1'), findsOneWidget);
    expect(find.text('Nenhum demoResult informado pela API.'), findsOneWidget);
  });

  testWidgets('renders sanitized demoResult and safe foundation messages',
      (tester) async {
    final repository = FakeExecutionRequestsRepository(
      demoExecuteResult: sensitiveDemoResult,
    );
    await tester.pumpWidget(
      TestApp(
        overrides: runtimeOverrides(
          repository: repository,
          requestsBuilder: (ref) async => const [queryRequest],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Execução demo controlada'), findsOneWidget);
    expect(find.textContaining('Resultado fictício'), findsOneWidget);
    expect(find.textContaining('Não executa query real'), findsOneWidget);
    expect(find.textContaining('Nenhum conector será chamado'), findsWidgets);
    expect(
      find.textContaining('Nenhuma fonte de cliente será acessada'),
      findsOneWidget,
    );
    expect(
      find.textContaining('Nenhum PDF/Excel/CSV real será gerado'),
      findsOneWidget,
    );

    await tester.ensureVisible(find.text('Executar demo controlado'));
    await tester.tap(find.text('Executar demo controlado'));
    await tester.pumpAndSettle();

    expect(find.text('Jan demo'), findsOneWidget);
    expect(find.text('apiKey'), findsNothing);
    expect(find.text('real-secret-value'), findsNothing);
    expect(find.text('token_metric'), findsNothing);
  });

  testWidgets('shows sanitized demo execute error with request identifiers',
      (tester) async {
    final repository = FakeExecutionRequestsRepository(
      demoExecuteError: const AppError(
        type: AppErrorType.validation,
        message: 'Demo recusada com mensagem segura.',
        requestId: 'demo-req-1',
        correlationId: 'demo-corr-1',
      ),
    );
    await tester.pumpWidget(
      TestApp(
        overrides: runtimeOverrides(
          repository: repository,
          requestsBuilder: (ref) async => const [queryRequest],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Executar demo controlado'));
    await tester.tap(find.text('Executar demo controlado'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Demo recusada'), findsOneWidget);
    expect(find.textContaining('demo-req-1'), findsOneWidget);
    expect(find.textContaining('demo-corr-1'), findsOneWidget);
    expect(find.textContaining('Exception'), findsNothing);
  });

  testWidgets('invalidates list detail and timeline after demo execute',
      (tester) async {
    var listLoads = 0;
    final repository = FakeExecutionRequestsRepository(
      demoExecuteResult: completedDemoResult,
    );
    await tester.pumpWidget(
      TestApp(
        overrides: runtimeOverrides(
          repository: repository,
          requestsBuilder: (ref) async {
            listLoads += 1;
            return const [queryRequest];
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    final initialListLoads = listLoads;
    final initialDetailLoads = repository.fetchDetailCalls;
    final initialEventLoads = repository.listEventsCalls;

    await tester.ensureVisible(find.text('Executar demo controlado'));
    await tester.tap(find.text('Executar demo controlado'));
    await tester.pumpAndSettle();

    expect(listLoads, greaterThan(initialListLoads));
    expect(repository.fetchDetailCalls, greaterThan(initialDetailLoads));
    expect(repository.listEventsCalls, greaterThan(initialEventLoads));
  });
}
