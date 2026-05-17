import 'package:delfos_web/shared/widgets/catalog/catalog_models.dart';
import 'package:delfos_web/shared/widgets/catalog/catalog_stat_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child, {Brightness brightness = Brightness.light}) {
  return MaterialApp(
    theme: ThemeData(brightness: brightness),
    home: Scaffold(
      body: Padding(padding: const EdgeInsets.all(16), child: child),
    ),
  );
}

void main() {
  testWidgets('renders label, value and description', (tester) async {
    await tester.pumpWidget(
      _host(
        const CatalogStatCard(
          stat: CatalogStat(
            label: 'Conexões',
            value: '12',
            description: 'Fontes declaradas',
            icon: Icons.cable_outlined,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Conexões'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('Fontes declaradas'), findsOneWidget);
    expect(find.byIcon(Icons.cable_outlined), findsOneWidget);
  });

  testWidgets('renders flat at rest (no resting shadow)', (tester) async {
    await tester.pumpWidget(
      _host(
        const CatalogStatCard(
          stat: CatalogStat(label: 'Datasets', value: '4'),
        ),
      ),
    );

    final container = tester.widget<Container>(
      find
          .descendant(
            of: find.byType(CatalogStatCard),
            matching: find.byType(Container),
          )
          .first,
    );
    final decoration = container.decoration! as BoxDecoration;
    expect(decoration.boxShadow, anyOf(isNull, isEmpty));
  });

  testWidgets('every tone renders in light and dark themes', (tester) async {
    for (final brightness in Brightness.values) {
      for (final tone in CatalogBadgeTone.values) {
        await tester.pumpWidget(
          _host(
            CatalogStatCard(
              stat: CatalogStat(
                label: tone.name,
                value: '1',
                icon: Icons.insights_outlined,
                tone: tone,
              ),
            ),
            brightness: brightness,
          ),
        );

        expect(
          find.text(tone.name),
          findsOneWidget,
          reason: 'tone ${tone.name} ($brightness) should render',
        );
      }
    }
  });

  testWidgets('renders only the provided stat — no secrets', (tester) async {
    await tester.pumpWidget(
      _host(
        const CatalogStatCard(
          stat: CatalogStat(label: 'Credenciais', value: '3'),
        ),
      ),
    );

    expect(find.textContaining('admin-key'), findsNothing);
    expect(find.textContaining('Bearer '), findsNothing);
  });
}
