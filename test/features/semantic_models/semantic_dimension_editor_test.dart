import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:delfos_web/features/semantic_models/presentation/widgets/semantic_dimension_editor.dart';
import 'package:delfos_web/features/semantic_models/presentation/widgets/semantic_dimension_form_state.dart';

void main() {
  testWidgets('renders fields, cardinality helper and remove action',
      (tester) async {
    final state = DimensionFormState.empty();
    var removed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: SemanticDimensionEditor(
              index: 0,
              state: state,
              onChanged: () {},
              onRemove: () => removed = true,
            ),
          ),
        ),
      ),
    );

    expect(find.textContaining('hint declarativo'), findsWidgets);
    expect(find.textContaining('Key obrigatória.'), findsOneWidget);

    await tester.tap(find.byTooltip('Remover dimensão'));
    await tester.pump();
    expect(removed, isTrue);
  });
}
