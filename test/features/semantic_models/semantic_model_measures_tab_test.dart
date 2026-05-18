import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:delfos_web/features/semantic_models/presentation/widgets/semantic_measure_form_state.dart';
import 'package:delfos_web/features/semantic_models/presentation/widgets/semantic_model_measures_tab.dart';

void main() {
  testWidgets('shows empty state then add button triggers callback',
      (tester) async {
    var added = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SemanticModelMeasuresTab(
            measures: const <MeasureFormState>[],
            onAdd: () => added = true,
            onRemove: (_) {},
            onChanged: () {},
          ),
        ),
      ),
    );

    expect(find.textContaining('Nenhuma métrica'), findsOneWidget);
    await tester.tap(find.text('Adicionar métrica'));
    await tester.pump();
    expect(added, isTrue);
  });
}
