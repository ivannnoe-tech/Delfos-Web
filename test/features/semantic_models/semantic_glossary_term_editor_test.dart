import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:delfos_web/features/semantic_models/presentation/widgets/semantic_glossary_term_editor.dart';
import 'package:delfos_web/features/semantic_models/presentation/widgets/semantic_glossary_term_form_state.dart';

void main() {
  testWidgets('renders term fields, AI-disclaimer helper and remove action',
      (tester) async {
    final state = GlossaryTermFormState.empty();
    var removed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: SemanticGlossaryTermEditor(
              index: 0,
              state: state,
              knownMeasureKeys: const {'pedidos'},
              knownDimensionKeys: const {'cidade'},
              onChanged: () {},
              onRemove: () => removed = true,
            ),
          ),
        ),
      ),
    );

    expect(find.textContaining('não ativa IA real'), findsWidgets);
    expect(find.textContaining('Key obrigatória.'), findsOneWidget);

    await tester.tap(find.byTooltip('Remover termo'));
    await tester.pump();
    expect(removed, isTrue);
  });
}
