import 'package:delfos_web/shared/widgets/delfos_drawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('drawer renders title, subtitle, leading and body',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DelfosDrawer(
            title: 'Editar conexão',
            subtitle: 'Configuração declarativa',
            leading: const Icon(Icons.link),
            onClose: () {},
            child: const Text('Corpo do painel'),
          ),
        ),
      ),
    );

    expect(find.text('Editar conexão'), findsOneWidget);
    expect(find.text('Configuração declarativa'), findsOneWidget);
    expect(find.byIcon(Icons.link), findsOneWidget);
    expect(find.text('Corpo do painel'), findsOneWidget);
  });

  testWidgets('drawer close button invokes onClose', (tester) async {
    var closed = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DelfosDrawer(
            title: 'Painel',
            onClose: () => closed = true,
            child: const Text('Corpo'),
          ),
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.close));
    expect(closed, isTrue);
  });

  testWidgets('drawer renders footer actions', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DelfosDrawer(
            title: 'Painel',
            onClose: () {},
            actions: [
              TextButton(onPressed: () {}, child: const Text('Descartar')),
              FilledButton(onPressed: () {}, child: const Text('Aplicar')),
            ],
            child: const Text('Corpo'),
          ),
        ),
      ),
    );

    expect(find.text('Descartar'), findsOneWidget);
    expect(find.text('Aplicar'), findsOneWidget);
  });

  testWidgets('DelfosDrawer.show presents the panel', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => DelfosDrawer.show(
                context,
                drawer: DelfosDrawer(
                  title: 'Painel aberto',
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
    expect(find.text('Painel aberto'), findsOneWidget);
  });

  testWidgets('drawer title is exposed as an accessible header',
      (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DelfosDrawer(
            title: 'Editar conexão',
            onClose: () {},
            child: const Text('Corpo'),
          ),
        ),
      ),
    );

    expect(
      tester.getSemantics(find.text('Editar conexão')),
      matchesSemantics(label: 'Editar conexão', isHeader: true),
    );
    handle.dispose();
  });

  testWidgets('drawer close button exposes an accessible tooltip',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DelfosDrawer(
            title: 'Painel',
            onClose: () {},
            child: const Text('Corpo'),
          ),
        ),
      ),
    );

    final closeButton = tester.widget<IconButton>(
      find.ancestor(
        of: find.byIcon(Icons.close),
        matching: find.byType(IconButton),
      ),
    );
    expect(closeButton.tooltip, 'Fechar');
  });

  testWidgets('drawer renders in dark theme without crashing', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: Scaffold(
          body: DelfosDrawer(
            title: 'Painel',
            onClose: () {},
            child: const Text('Corpo'),
          ),
        ),
      ),
    );

    expect(find.text('Painel'), findsOneWidget);
  });

  testWidgets('drawer does not render secret or admin-key text',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DelfosDrawer(
            title: 'Painel',
            onClose: () {},
            child: const Text('Conteúdo seguro'),
          ),
        ),
      ),
    );

    expect(find.textContaining('admin-key'), findsNothing);
    expect(find.textContaining('DELFOS_ADMIN_KEY'), findsNothing);
  });
}
