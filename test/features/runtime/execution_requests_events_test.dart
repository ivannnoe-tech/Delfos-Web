import 'dart:async';

import 'package:delfos_web/core/error/app_error.dart';
import 'package:delfos_web/features/runtime/domain/execution_request.dart';
import 'package:delfos_web/features/runtime/domain/execution_request_event.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'execution_requests_test_helpers.dart';

void main() {
  testWidgets('viewer does not see create action', (tester) async {
    await tester.pumpWidget(
      TestApp(
        overrides: runtimeOverrides(
          config: viewerConfig,
          requestsBuilder: (ref) async => const [queryRequest],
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
      TestApp(
        overrides: runtimeOverrides(
          repository: FakeExecutionRequestsRepository(
            eventsFuture: eventsCompleter.future,
          ),
          requestsBuilder: (ref) async => const [queryRequest],
        ),
      ),
    );

    await tester.pump();
    expect(find.text('Carregando timeline foundation'), findsOneWidget);
    eventsCompleter.complete(const <ExecutionRequestEvent>[]);
    await tester.pumpAndSettle();
    expect(find.text('Nenhum evento encontrado'), findsOneWidget);

    await tester.pumpWidget(
      TestApp(
        overrides: runtimeOverrides(
          repository: FakeExecutionRequestsRepository(
            eventsError: const AppError(
              type: AppErrorType.validation,
              message: 'Erro sanitizado de eventos.',
              requestId: 'events-req-1',
              correlationId: 'events-corr-1',
            ),
          ),
          requestsBuilder: (ref) async => const [queryRequest],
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
    final repository = FakeExecutionRequestsRepository();
    await tester.pumpWidget(
      TestApp(
        overrides: runtimeOverrides(
          repository: repository,
          requestsBuilder: (ref) async => const [queryRequest],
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
    final repository = FakeExecutionRequestsRepository();
    await tester.pumpWidget(
      TestApp(
        overrides: runtimeOverrides(
          repository: repository,
          requestsBuilder: (ref) async => const [queryRequest],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await createEvent(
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
      await createEvent(tester, eventType: type);
      expect(repository.createdEvents.last.eventType, type);
    }
  });

  testWidgets('shows sanitized mutation error with request identifiers',
      (tester) async {
    final repository = FakeExecutionRequestsRepository(
      createError: const AppError(
        type: AppErrorType.validation,
        message: 'Revise os parametros enviados.',
        requestId: 'create-req-1',
        correlationId: 'create-corr-1',
      ),
    );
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
    expect(
      find.textContaining('Revise os parametros enviados.'),
      findsOneWidget,
    );
    expect(find.textContaining('create-req-1'), findsOneWidget);
    expect(find.textContaining('create-corr-1'), findsOneWidget);
  });
}
