import 'package:delfos_web/shared/widgets/catalog/catalog_entity_card.dart';
import 'package:delfos_web/shared/widgets/catalog/catalog_icon_wrap.dart';
import 'package:delfos_web/shared/widgets/catalog/catalog_models.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host({required Widget child, Brightness brightness = Brightness.light}) {
  return MaterialApp(
    theme: ThemeData(brightness: brightness),
    home: Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: child,
      ),
    ),
  );
}

void main() {
  testWidgets('renders title, subtitle and description', (tester) async {
    await tester.pumpWidget(
      _host(
        child: CatalogEntityCard(
          title: 'Dataset de vendas',
          subtitle: 'sales_orders',
          description: 'Catálogo declarativo de pedidos.',
          onTap: () {},
        ),
      ),
    );

    expect(find.text('Dataset de vendas'), findsOneWidget);
    expect(find.text('sales_orders'), findsOneWidget);
    expect(find.text('Catálogo declarativo de pedidos.'), findsOneWidget);
  });

  testWidgets('renders metric labels and values', (tester) async {
    await tester.pumpWidget(
      _host(
        child: CatalogEntityCard(
          title: 'Dataset de vendas',
          subtitle: 'sales_orders',
          onTap: () {},
          metrics: const [
            CatalogMetric(label: 'Campos', value: '12'),
            CatalogMetric(label: 'Status', value: 'Ativo'),
          ],
        ),
      ),
    );

    expect(find.text('Campos'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('Status'), findsOneWidget);
    expect(find.text('Ativo'), findsOneWidget);
  });

  testWidgets('fires onTap when the card is tapped', (tester) async {
    var taps = 0;

    await tester.pumpWidget(
      _host(
        child: CatalogEntityCard(
          title: 'Dataset de vendas',
          subtitle: 'sales_orders',
          onTap: () => taps++,
        ),
      ),
    );
    await tester.tap(find.text('Dataset de vendas'));

    expect(taps, 1);
  });

  testWidgets('renders flat at rest (no resting elevation)', (tester) async {
    await tester.pumpWidget(
      _host(
        child: CatalogEntityCard(
          title: 'Dataset de vendas',
          subtitle: 'sales_orders',
          onTap: () {},
        ),
      ),
    );

    final material = tester.widget<Material>(
      find
          .descendant(
            of: find.byType(CatalogEntityCard),
            matching: find.byType(Material),
          )
          .first,
    );
    expect(material.elevation, 0);
  });

  testWidgets('lifts with an elevation on hover', (tester) async {
    await tester.pumpWidget(
      _host(
        child: CatalogEntityCard(
          title: 'Dataset de vendas',
          subtitle: 'sales_orders',
          onTap: () {},
        ),
      ),
    );

    Material material() => tester.widget<Material>(
          find
              .descendant(
                of: find.byType(CatalogEntityCard),
                matching: find.byType(Material),
              )
              .first,
        );

    expect(material().elevation, 0);

    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    addTearDown(gesture.removePointer);
    await gesture.moveTo(tester.getCenter(find.byType(CatalogEntityCard)));
    await tester.pumpAndSettle();

    final animatedContainer = tester.widget<AnimatedContainer>(
      find
          .descendant(
            of: find.byType(CatalogEntityCard),
            matching: find.byType(AnimatedContainer),
          )
          .first,
    );
    final decoration = animatedContainer.decoration! as BoxDecoration;
    expect(decoration.boxShadow, isNotNull);
    expect(decoration.boxShadow, isNotEmpty);
  });

  testWidgets('renders the mono key line, leading icon-wrap and meta-line',
      (tester) async {
    await tester.pumpWidget(
      _host(
        child: CatalogEntityCard(
          title: 'Dataset de vendas',
          subtitle: 'sales_orders',
          keyMono: 'delfos.commerce.orders',
          leadingIcon: Icons.storage_outlined,
          leadingTone: CatalogBadgeTone.primary,
          onTap: () {},
          metaItems: const [
            CatalogMetaItem(label: '18 campos', icon: Icons.view_column),
            CatalogMetaItem(label: 'Sync 12s', icon: Icons.schedule),
          ],
        ),
      ),
    );

    expect(find.text('delfos.commerce.orders'), findsOneWidget);
    expect(find.byType(CatalogIconWrap), findsOneWidget);
    expect(find.text('18 campos'), findsOneWidget);
    expect(find.text('Sync 12s'), findsOneWidget);
  });

  testWidgets('does not render a secret-looking value by default',
      (tester) async {
    await tester.pumpWidget(
      _host(
        child: CatalogEntityCard(
          title: 'Credencial Totvs',
          subtitle: 'ID abc123',
          keyMono: 'ID abc123',
          onTap: () {},
        ),
      ),
    );

    expect(find.textContaining('admin-key'), findsNothing);
    expect(find.textContaining('Bearer '), findsNothing);
  });

  testWidgets('exposes the trailing action with its tooltip when provided',
      (tester) async {
    var actions = 0;

    await tester.pumpWidget(
      _host(
        child: CatalogEntityCard(
          title: 'Dataset de vendas',
          subtitle: 'sales_orders',
          onTap: () {},
          onTrailingAction: () => actions++,
          trailingActionTooltip: 'Abrir detalhe',
        ),
      ),
    );
    await tester.tap(find.byTooltip('Abrir detalhe'));

    expect(actions, 1);
  });

  testWidgets('renders in dark theme without crashing', (tester) async {
    await tester.pumpWidget(
      _host(
        brightness: Brightness.dark,
        child: CatalogEntityCard(
          title: 'Dataset de vendas',
          subtitle: 'sales_orders',
          keyMono: 'delfos.commerce.orders',
          leadingIcon: Icons.storage_outlined,
          leadingTone: CatalogBadgeTone.primary,
          description: 'Catálogo declarativo de pedidos.',
          onTap: () {},
          metaItems: const [
            CatalogMetaItem(label: '18 campos', icon: Icons.view_column),
          ],
        ),
      ),
    );

    expect(find.text('Dataset de vendas'), findsOneWidget);
    expect(find.text('delfos.commerce.orders'), findsOneWidget);
    expect(find.byType(CatalogIconWrap), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
