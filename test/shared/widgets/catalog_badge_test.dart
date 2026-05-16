import 'package:delfos_web/shared/widgets/catalog/catalog_badge.dart';
import 'package:delfos_web/shared/widgets/catalog/catalog_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders the label for every tone in light and dark themes',
      (tester) async {
    for (final brightness in Brightness.values) {
      for (final tone in CatalogBadgeTone.values) {
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(brightness: brightness),
            home: Scaffold(
              body: Center(child: CatalogBadge(label: tone.name, tone: tone)),
            ),
          ),
        );

        expect(
          find.text(tone.name),
          findsOneWidget,
          reason: 'tone ${tone.name} ($brightness) should render',
        );

        // Solid tonal background (not a translucent foreground).
        final container = tester.widget<Container>(
          find
              .descendant(
                of: find.byType(CatalogBadge),
                matching: find.byType(Container),
              )
              .first,
        );
        final decoration = container.decoration! as BoxDecoration;
        expect(
          decoration.color!.a,
          1.0,
          reason: 'tone ${tone.name} background should be opaque',
        );
      }
    }
  });

  testWidgets('renders an optional icon', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: CatalogBadge(label: 'Pronto', icon: Icons.check),
          ),
        ),
      ),
    );

    expect(find.text('Pronto'), findsOneWidget);
    expect(find.byIcon(Icons.check), findsOneWidget);
  });
}
