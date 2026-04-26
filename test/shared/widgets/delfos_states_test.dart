import 'package:delfos_web/shared/widgets/delfos_states.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders error state with retry action', (tester) async {
    var retried = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DelfosErrorState(
            title: 'Falha ao carregar',
            description: 'Tente novamente.',
            requestId: 'req-123',
            onRetry: () {
              retried = true;
            },
          ),
        ),
      ),
    );

    expect(find.text('Falha ao carregar'), findsOneWidget);
    expect(find.textContaining('req-123'), findsOneWidget);

    await tester.tap(find.text('Tentar novamente'));

    expect(retried, isTrue);
  });
}
