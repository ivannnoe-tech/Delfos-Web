import 'dart:async';

import 'package:delfos_web/core/error/app_error.dart';
import 'package:delfos_web/features/runtime/domain/execution_request_dry_run.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'execution_requests_test_helpers.dart';

void main() {
  testWidgets('shows dry-run action for owner, admin and operator only',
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

      expect(find.text('Verificar prontidão'), findsOneWidget);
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

    expect(find.text('Verificar prontidão'), findsNothing);
  });

  testWidgets('shows local loading and ready dry-run result', (tester) async {
    final completer = Completer<ExecutionRequestDryRunResult>();
    final repository = FakeExecutionRequestsRepository(
      dryRunFuture: completer.future,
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

    await tester.ensureVisible(find.text('Verificar prontidão'));
    await tester.tap(find.text('Verificar prontidão'));
    await tester.pump();

    expect(repository.dryRunCalls, 1);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete(readyDryRunResult);
    await tester.pumpAndSettle();

    expect(find.text('ready=true'), findsOneWidget);
    expect(find.text('accepted'), findsWidgets);
    expect(find.text('query_definition_found'), findsOneWidget);
    expect(find.text('dry_run_readiness_checked'), findsOneWidget);
  });

  testWidgets('shows blocked dry-run result with sanitized items',
      (tester) async {
    final repository = FakeExecutionRequestsRepository(
      dryRunResult: blockedDryRunResult,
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

    await tester.ensureVisible(find.text('Verificar prontidão'));
    await tester.tap(find.text('Verificar prontidão'));
    await tester.pumpAndSettle();

    expect(find.text('ready=false'), findsOneWidget);
    expect(find.text('blocked'), findsWidgets);
    expect(find.text('dataset_missing'), findsOneWidget);
    expect(find.text('Dataset reference is missing.'), findsOneWidget);
    expect(find.text('apiKey'), findsNothing);
    expect(find.text('real-secret-value'), findsNothing);
    expect(find.text('token_warning'), findsNothing);
  });

  testWidgets('shows sanitized dry-run error with request identifiers',
      (tester) async {
    final repository = FakeExecutionRequestsRepository(
      dryRunError: const AppError(
        type: AppErrorType.validation,
        message: 'Dry-run recusado com mensagem segura.',
        requestId: 'dry-run-req-1',
        correlationId: 'dry-run-corr-1',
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

    await tester.ensureVisible(find.text('Verificar prontidão'));
    await tester.tap(find.text('Verificar prontidão'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Dry-run recusado'), findsOneWidget);
    expect(find.textContaining('dry-run-req-1'), findsOneWidget);
    expect(find.textContaining('dry-run-corr-1'), findsOneWidget);
    expect(find.textContaining('Exception'), findsNothing);
  });

  testWidgets('invalidates list detail and timeline after dry-run',
      (tester) async {
    var listLoads = 0;
    final repository = FakeExecutionRequestsRepository(
      dryRunResult: readyDryRunResult,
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

    await tester.ensureVisible(find.text('Verificar prontidão'));
    await tester.tap(find.text('Verificar prontidão'));
    await tester.pumpAndSettle();

    expect(listLoads, greaterThan(initialListLoads));
    expect(repository.fetchDetailCalls, greaterThan(initialDetailLoads));
    expect(repository.listEventsCalls, greaterThan(initialEventLoads));
  });
}
