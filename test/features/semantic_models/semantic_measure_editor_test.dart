import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:delfos_web/features/semantic_models/presentation/widgets/semantic_measure_editor.dart';
import 'package:delfos_web/features/semantic_models/presentation/widgets/semantic_measure_form_state.dart';

void main() {
  testWidgets('renders fields, a remove action and live warnings',
      (tester) async {
    final state = MeasureFormState.empty();
    var removed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: SemanticMeasureEditor(
              index: 0,
              state: state,
              onChanged: () {},
              onRemove: () => removed = true,
            ),
          ),
        ),
      ),
    );

    expect(find.textContaining('Key obrigatória.'), findsOneWidget);
    expect(find.textContaining('Nome obrigatório.'), findsOneWidget);

    await tester.tap(find.byTooltip('Remover métrica'));
    await tester.pump();
    expect(removed, isTrue);
  });
}
