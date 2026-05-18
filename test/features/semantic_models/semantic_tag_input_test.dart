import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:delfos_web/features/semantic_models/presentation/widgets/semantic_tag_input.dart';

void main() {
  testWidgets('adds and removes tags', (tester) async {
    final tags = <String>['comercial'];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => SemanticTagInput(
              label: 'Tags',
              values: tags,
              onChanged: (next) => setState(() {
                tags
                  ..clear()
                  ..addAll(next);
              }),
            ),
          ),
        ),
      ),
    );

    expect(find.text('comercial'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'novo');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(tags, contains('novo'));

    await tester.tap(find.byIcon(Icons.close).first);
    await tester.pumpAndSettle();
    expect(tags, isNot(contains('comercial')));
  });
}
