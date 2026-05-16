import 'package:delfos_web/shared/widgets/delfos_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child) {
  return MaterialApp(home: Scaffold(body: Center(child: child)));
}

void main() {
  testWidgets('badge renders its label', (tester) async {
    await tester.pumpWidget(_host(const DelfosBadge(label: 'Ativo')));

    expect(find.text('Ativo'), findsOneWidget);
  });

  testWidgets('badge renders an optional icon', (tester) async {
    await tester.pumpWidget(
      _host(
        const DelfosBadge(label: 'Rascunho', icon: Icons.edit_outlined),
      ),
    );

    expect(find.text('Rascunho'), findsOneWidget);
    expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
  });

  testWidgets('badge without icon renders no icon', (tester) async {
    await tester.pumpWidget(_host(const DelfosBadge(label: 'Arquivado')));

    expect(find.text('Arquivado'), findsOneWidget);
    expect(find.byType(Icon), findsNothing);
  });

  testWidgets('badge with a tone renders its label and optional dot',
      (tester) async {
    await tester.pumpWidget(
      _host(
        const DelfosBadge(
          label: 'Ativo',
          tone: DelfosBadgeTone.success,
          showDot: true,
        ),
      ),
    );

    expect(find.text('Ativo'), findsOneWidget);
  });

  testWidgets('badge adapts to dark theme without crashing', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: const Scaffold(
          body: Center(child: DelfosBadge(label: 'Tenant')),
        ),
      ),
    );

    expect(find.text('Tenant'), findsOneWidget);
  });
}
