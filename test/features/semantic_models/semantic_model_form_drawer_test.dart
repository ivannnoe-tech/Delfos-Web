import 'package:delfos_web/features/semantic_models/presentation/widgets/semantic_model_form_drawer.dart';
import 'package:delfos_web/shared/widgets/delfos_input.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('opens, goes to Métricas, adds a measure, saves', (tester) async {
    SemanticModelFormResult? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                result = await SemanticModelFormDrawer.show(
                  context,
                  title: 'Novo modelo semântico',
                  submitLabel: 'Criar modelo',
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    // Fill identity fields — DelfosInput renders a Text label sibling of the
    // TextField, so we locate via widgetWithText(DelfosInput, label) and then
    // descend into the TextField inside it.
    await tester.enterText(
      find.descendant(
        of: find.widgetWithText(DelfosInput, 'Model key'),
        matching: find.byType(TextField),
      ),
      'commercial_demo',
    );
    await tester.enterText(
      find.descendant(
        of: find.widgetWithText(DelfosInput, 'Nome').first,
        matching: find.byType(TextField),
      ),
      'Comercial Demo',
    );

    // Navigate to Métricas tab.
    await tester.tap(find.text('Métricas'));
    await tester.pumpAndSettle();

    // Add one measure.
    await tester.tap(find.text('Adicionar métrica'));
    await tester.pumpAndSettle();
    expect(find.text('Métrica 1'), findsOneWidget);

    // Enter a key for the measure. 'Key' label only exists in the measure editor.
    await tester.enterText(
      find.descendant(
        of: find.widgetWithText(DelfosInput, 'Key').first,
        matching: find.byType(TextField),
      ),
      'faturamento',
    );

    // Tap submit.
    await tester.tap(find.text('Criar modelo'));
    await tester.pumpAndSettle();

    expect(result, isNotNull);
    expect(result!.modelKey, 'commercial_demo');
    expect(result!.measures, hasLength(1));
    expect(result!.measures.first['key'], 'faturamento');
  });

  testWidgets('duplicate measure keys block save', (tester) async {
    SemanticModelFormResult? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                result = await SemanticModelFormDrawer.show(
                  context,
                  title: 'Novo',
                  submitLabel: 'Criar modelo',
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    // Fill required identity fields.
    await tester.enterText(
      find.descendant(
        of: find.widgetWithText(DelfosInput, 'Model key'),
        matching: find.byType(TextField),
      ),
      'm',
    );
    await tester.enterText(
      find.descendant(
        of: find.widgetWithText(DelfosInput, 'Nome').first,
        matching: find.byType(TextField),
      ),
      'M',
    );

    // Navigate to Métricas and add two measures.
    await tester.tap(find.text('Métricas'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Adicionar métrica'));
    await tester.tap(find.text('Adicionar métrica'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Adicionar métrica'));
    await tester.tap(find.text('Adicionar métrica'));
    await tester.pumpAndSettle();

    // Enter the same key in both measures to create a duplicate.
    final keyInputs = find.widgetWithText(DelfosInput, 'Key');
    for (final element in keyInputs.evaluate()) {
      final keyTextField = find.descendant(
        of: find.byWidget(element.widget),
        matching: find.byType(TextField),
      );
      await tester.enterText(keyTextField, 'dup');
    }
    await tester.pump();

    // Attempt to save — should be blocked.
    await tester.tap(find.text('Criar modelo'));
    await tester.pumpAndSettle();

    // Result must still be null (save was blocked).
    expect(result, isNull);
    // Qualidade tab should now show the duplicate warning.
    expect(find.textContaining('key duplicada'), findsWidgets);
  });
}
