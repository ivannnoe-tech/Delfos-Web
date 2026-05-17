import 'package:delfos_web/shared/widgets/catalog/catalog_detail_panel.dart';
import 'package:delfos_web/shared/widgets/catalog/catalog_icon_wrap.dart';
import 'package:delfos_web/shared/widgets/catalog/catalog_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host({required Widget child, Brightness brightness = Brightness.light}) {
  return MaterialApp(
    theme: ThemeData(brightness: brightness),
    home: Scaffold(
      body: SingleChildScrollView(
        child: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
    ),
  );
}

void main() {
  testWidgets('renders title, sections and the mono key pill', (tester) async {
    await tester.pumpWidget(
      _host(
        child: const CatalogDetailPanel(
          title: 'orders',
          subtitle: 'delfos.commerce.orders',
          keyMono: 'delfos.commerce.orders',
          leadingIcon: Icons.storage_outlined,
          leadingTone: CatalogBadgeTone.primary,
          sections: [
            CatalogDetailSection(
              title: 'Resumo',
              children: [Text('Conteúdo declarativo')],
            ),
          ],
        ),
      ),
    );

    expect(find.text('orders'), findsOneWidget);
    expect(find.text('delfos.commerce.orders'), findsOneWidget);
    expect(find.text('Resumo'), findsOneWidget);
    expect(find.text('Conteúdo declarativo'), findsOneWidget);
    expect(find.byType(CatalogIconWrap), findsOneWidget);
  });

  testWidgets('fires onClose when the close action is tapped', (tester) async {
    var closes = 0;

    await tester.pumpWidget(
      _host(
        child: CatalogDetailPanel(
          title: 'orders',
          subtitle: 'delfos.commerce.orders',
          onClose: () => closes++,
          sections: const [
            CatalogDetailSection(title: 'Resumo', children: [Text('x')]),
          ],
        ),
      ),
    );
    await tester.tap(find.byTooltip('Fechar detalhes'));

    expect(closes, 1);
  });

  testWidgets('falls back to the subtitle when no mono key is given',
      (tester) async {
    await tester.pumpWidget(
      _host(
        child: const CatalogDetailPanel(
          title: 'orders',
          subtitle: 'ID abc123',
          sections: [
            CatalogDetailSection(title: 'Resumo', children: [Text('x')]),
          ],
        ),
      ),
    );

    expect(find.text('ID abc123'), findsOneWidget);
  });

  testWidgets('renders in dark theme without crashing', (tester) async {
    await tester.pumpWidget(
      _host(
        brightness: Brightness.dark,
        child: const CatalogDetailPanel(
          title: 'orders',
          subtitle: 'delfos.commerce.orders',
          keyMono: 'delfos.commerce.orders',
          leadingIcon: Icons.storage_outlined,
          leadingTone: CatalogBadgeTone.primary,
          sections: [
            CatalogDetailSection(
              title: 'Resumo',
              children: [Text('Conteúdo declarativo')],
            ),
          ],
        ),
      ),
    );

    expect(find.text('orders'), findsOneWidget);
    expect(find.text('Resumo'), findsOneWidget);
    expect(find.byType(CatalogIconWrap), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
