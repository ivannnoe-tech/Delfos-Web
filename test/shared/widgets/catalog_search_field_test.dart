import 'package:delfos_web/shared/widgets/catalog/catalog_search_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child, {Brightness brightness = Brightness.light}) {
  return MaterialApp(
    theme: ThemeData(brightness: brightness),
    home: Scaffold(body: child),
  );
}

void main() {
  testWidgets('search field renders the hint and search icon', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      _host(
        CatalogSearchField(
          controller: controller,
          onChanged: (_) {},
          hintText: 'Buscar dataset',
        ),
      ),
    );

    expect(find.text('Buscar dataset'), findsOneWidget);
    expect(find.byIcon(Icons.search), findsOneWidget);
  });

  testWidgets('search field forwards onChanged', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    String? changed;

    await tester.pumpWidget(
      _host(
        CatalogSearchField(
          controller: controller,
          onChanged: (value) => changed = value,
          hintText: 'Buscar',
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), 'orders');
    expect(changed, 'orders');
  });

  testWidgets('search field shows clear action only when there is text',
      (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      _host(
        CatalogSearchField(
          controller: controller,
          onChanged: (_) {},
          hintText: 'Buscar',
        ),
      ),
    );

    expect(find.byIcon(Icons.close), findsNothing);

    await tester.enterText(find.byType(TextField), 'abc');
    await tester.pump();
    expect(find.byIcon(Icons.close), findsOneWidget);
  });

  testWidgets('search field clear action empties the controller',
      (tester) async {
    final controller = TextEditingController(text: 'orders');
    addTearDown(controller.dispose);
    String? changed;

    await tester.pumpWidget(
      _host(
        CatalogSearchField(
          controller: controller,
          onChanged: (value) => changed = value,
          hintText: 'Buscar',
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.close));
    await tester.pump();

    expect(controller.text, isEmpty);
    expect(changed, isEmpty);
  });

  testWidgets('search field renders in dark theme without crashing',
      (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      _host(
        CatalogSearchField(
          controller: controller,
          onChanged: (_) {},
          hintText: 'Buscar',
        ),
        brightness: Brightness.dark,
      ),
    );

    expect(find.byIcon(Icons.search), findsOneWidget);
  });

  testWidgets('clear action exposes accessible button semantics',
      (tester) async {
    final controller = TextEditingController(text: 'orders');
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      _host(
        CatalogSearchField(
          controller: controller,
          onChanged: (_) {},
          hintText: 'Buscar',
        ),
      ),
    );

    // The clear glyph must be reachable as a labelled button, not just by
    // pointer — the focus/a11y fix from Phase G.
    final clearSemantics = tester
        .widgetList<Semantics>(find.byType(Semantics))
        .where((s) => s.properties.label == 'Limpar busca')
        .toList();
    expect(clearSemantics, isNotEmpty);
    expect(clearSemantics.first.properties.button, isTrue);
  });
}
