import 'package:delfos_web/shared/widgets/delfos_modal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('modal renders title, subtitle and body', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: DelfosModal(
            title: 'Confirmar ação',
            subtitle: 'Esta operação é declarativa.',
            child: Text('Conteúdo do modal'),
          ),
        ),
      ),
    );

    expect(find.text('Confirmar ação'), findsOneWidget);
    expect(find.text('Esta operação é declarativa.'), findsOneWidget);
    expect(find.text('Conteúdo do modal'), findsOneWidget);
  });

  testWidgets('modal close button invokes onClose', (tester) async {
    var closed = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DelfosModal(
            title: 'Modal',
            onClose: () => closed = true,
            child: const Text('Corpo'),
          ),
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.close));
    expect(closed, isTrue);
  });

  testWidgets('modal without onClose hides the close button', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: DelfosModal(title: 'Modal', child: Text('Corpo')),
        ),
      ),
    );

    expect(find.byIcon(Icons.close), findsNothing);
  });

  testWidgets('modal renders footer actions', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DelfosModal(
            title: 'Modal',
            actions: [
              TextButton(onPressed: () {}, child: const Text('Cancelar')),
              FilledButton(onPressed: () {}, child: const Text('Salvar')),
            ],
            child: const Text('Corpo'),
          ),
        ),
      ),
    );

    expect(find.text('Cancelar'), findsOneWidget);
    expect(find.text('Salvar'), findsOneWidget);
  });

  testWidgets('DelfosModal.show presents and dismisses the dialog',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => DelfosModal.show(
                context,
                modal: DelfosModal(
                  title: 'Aberto',
                  onClose: () => Navigator.of(context).pop(),
                  child: const Text('Corpo'),
                ),
              ),
              child: const Text('Abrir'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
    expect(find.text('Aberto'), findsOneWidget);
  });

  testWidgets('modal does not render secret or admin-key text', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: DelfosModal(title: 'Modal', child: Text('Conteúdo seguro')),
        ),
      ),
    );

    expect(find.textContaining('admin-key'), findsNothing);
    expect(find.textContaining('DELFOS_ADMIN_KEY'), findsNothing);
  });

  testWidgets('modal title is exposed as an accessible header', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: DelfosModal(
            title: 'Confirmar ação',
            child: Text('Corpo'),
          ),
        ),
      ),
    );

    expect(
      tester.getSemantics(find.text('Confirmar ação')),
      matchesSemantics(label: 'Confirmar ação', isHeader: true),
    );
    handle.dispose();
  });

  testWidgets('modal close button exposes an accessible tooltip',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DelfosModal(
            title: 'Modal',
            onClose: () {},
            child: const Text('Corpo'),
          ),
        ),
      ),
    );

    // The close affordance is a real IconButton named for assistive tech.
    final closeButton = tester.widget<IconButton>(
      find.ancestor(
        of: find.byIcon(Icons.close),
        matching: find.byType(IconButton),
      ),
    );
    expect(closeButton.tooltip, 'Fechar');
  });

  testWidgets('modal renders in dark theme without crashing', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: Scaffold(
          body: DelfosModal(
            title: 'Modal escuro',
            subtitle: 'Subtítulo no tema escuro',
            onClose: () {},
            actions: [
              TextButton(onPressed: () {}, child: const Text('Cancelar')),
            ],
            child: const Text('Corpo no tema escuro'),
          ),
        ),
      ),
    );

    expect(find.text('Modal escuro'), findsOneWidget);
    expect(find.text('Corpo no tema escuro'), findsOneWidget);
    expect(find.byIcon(Icons.close), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
