import 'package:delfos_web/shared/widgets/catalog/catalog_icon_wrap.dart';
import 'package:delfos_web/shared/widgets/catalog/catalog_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host({required Brightness brightness, required Widget child}) {
  return MaterialApp(
    theme: ThemeData(brightness: brightness),
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  testWidgets('renders the provided icon', (tester) async {
    await tester.pumpWidget(
      _host(
        brightness: Brightness.light,
        child: const CatalogIconWrap(
          icon: Icons.storage_outlined,
          tone: CatalogBadgeTone.primary,
        ),
      ),
    );

    expect(find.byIcon(Icons.storage_outlined), findsOneWidget);
  });

  testWidgets('neutral tone keeps a hairline border', (tester) async {
    await tester.pumpWidget(
      _host(
        brightness: Brightness.light,
        child: const CatalogIconWrap(
          icon: Icons.storage_outlined,
        ),
      ),
    );

    final container = tester.widget<Container>(
      find
          .descendant(
            of: find.byType(CatalogIconWrap),
            matching: find.byType(Container),
          )
          .first,
    );
    final decoration = container.decoration! as BoxDecoration;
    expect(decoration.border, isNotNull);
  });

  testWidgets('coloured tone drops the border', (tester) async {
    await tester.pumpWidget(
      _host(
        brightness: Brightness.light,
        child: const CatalogIconWrap(
          icon: Icons.storage_outlined,
          tone: CatalogBadgeTone.success,
        ),
      ),
    );

    final container = tester.widget<Container>(
      find
          .descendant(
            of: find.byType(CatalogIconWrap),
            matching: find.byType(Container),
          )
          .first,
    );
    final decoration = container.decoration! as BoxDecoration;
    expect(decoration.border, isNull);
  });

  testWidgets('renders in dark theme without throwing', (tester) async {
    await tester.pumpWidget(
      _host(
        brightness: Brightness.dark,
        child: const CatalogIconWrap(
          icon: Icons.hub_outlined,
          tone: CatalogBadgeTone.info,
        ),
      ),
    );

    expect(find.byIcon(Icons.hub_outlined), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
