import 'package:delfos_web/features/runtime/domain/execution_request_event.dart';
import 'package:delfos_web/features/runtime/presentation/widgets/execution_request_timeline_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Visual regression coverage for the Phase D.1 timeline item: the stepper
/// renders the declarative event hierarchy and never leaks sensitive values.
void main() {
  Future<void> pumpItem(
    WidgetTester tester,
    ExecutionRequestEvent event, {
    bool isLast = true,
    Brightness brightness = Brightness.light,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(brightness: brightness),
        home: Scaffold(
          body: SingleChildScrollView(
            child: ExecutionRequestTimelineItem(event: event, isLast: isLast),
          ),
        ),
      ),
    );
  }

  testWidgets('renders the event type, message, actor and transition chip',
      (tester) async {
    const event = ExecutionRequestEvent(
      id: 'event-1',
      tenantId: 'tenant-1',
      executionRequestId: 'exec-1',
      requestKey: 'exec_req_1',
      eventType: 'status_changed',
      previousStatus: 'queued',
      nextStatus: 'accepted',
      message: 'Status alterado pela foundation declarativa.',
      reason: 'runtime_foundation_only',
      actorId: 'operator-1',
      actorRole: 'operator',
      metadata: {'origin': 'admin_console'},
      createdAt: '2026-05-02T12:00:00.000Z',
    );

    await pumpItem(tester, event);

    expect(find.text('status_changed'), findsOneWidget);
    expect(
      find.text('Status alterado pela foundation declarativa.'),
      findsOneWidget,
    );
    expect(find.text('operator-1 · operator'), findsOneWidget);
    expect(find.text('queued → accepted'), findsOneWidget);
  });

  testWidgets('never renders secret values present in event payload',
      (tester) async {
    const event = ExecutionRequestEvent(
      id: 'event-2',
      tenantId: 'tenant-1',
      executionRequestId: 'exec-1',
      requestKey: 'exec_req_1',
      eventType: 'note_added',
      message: 'Nota administrativa segura.',
      reason: 'runtime_foundation_only',
      actorId: 'admin-1',
      actorRole: 'admin',
      metadata: {
        'token': 'real-secret-value',
        'password': 'another-secret',
      },
      createdAt: '2026-05-02T12:05:00.000Z',
    );

    await pumpItem(tester, event);

    expect(find.text('note_added'), findsOneWidget);
    expect(find.textContaining('real-secret-value'), findsNothing);
    expect(find.textContaining('another-secret'), findsNothing);
  });

  testWidgets('renders the timeline stepper in dark theme without crashing',
      (tester) async {
    const event = ExecutionRequestEvent(
      id: 'event-3',
      tenantId: 'tenant-1',
      executionRequestId: 'exec-1',
      requestKey: 'exec_req_1',
      eventType: 'status_changed',
      previousStatus: 'accepted',
      nextStatus: 'completed',
      message: 'Transição declarativa concluída.',
      reason: 'runtime_foundation_only',
      actorId: 'operator-1',
      actorRole: 'operator',
      metadata: {'origin': 'admin_console'},
      createdAt: '2026-05-02T12:10:00.000Z',
    );

    await pumpItem(tester, event, brightness: Brightness.dark);

    expect(find.text('status_changed'), findsOneWidget);
    expect(find.text('accepted → completed'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
