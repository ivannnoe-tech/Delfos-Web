import 'package:delfos_web/shared/widgets/delfos_icon_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child) {
  return MaterialApp(home: Scaffold(body: Center(child: child)));
}

void main() {
  testWidgets('renders the icon and fires onPressed when tapped',
      (tester) async {
    var taps = 0;

    await tester.pumpWidget(
      _host(
        DelfosIconButton(
          icon: Icons.close,
          tooltip: 'Fechar',
          onPressed: () => taps++,
        ),
      ),
    );

    expect(find.byIcon(Icons.close), findsOneWidget);

    await tester.tap(find.byTooltip('Fechar'));
    expect(taps, 1);
  });

  testWidgets('null onPressed renders a disabled button', (tester) async {
    await tester.pumpWidget(
      _host(
        const DelfosIconButton(
          icon: Icons.close,
          tooltip: 'Fechar',
          onPressed: null,
        ),
      ),
    );

    final button = tester.widget<IconButton>(find.byType(IconButton));
    expect(button.onPressed, isNull);
  });
}
