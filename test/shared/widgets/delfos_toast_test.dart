import 'package:delfos_web/shared/widgets/delfos_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(void Function(BuildContext) onTap) {
  return MaterialApp(
    home: Scaffold(
      body: Builder(
        builder: (context) => Center(
          child: ElevatedButton(
            onPressed: () => onTap(context),
            child: const Text('mostrar'),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('shows a toast message through the scaffold messenger',
      (tester) async {
    await tester.pumpWidget(
      _host(
        (context) => DelfosToast.show(
          context,
          message: 'Alteração salva',
          tone: DelfosToastTone.success,
        ),
      ),
    );

    await tester.tap(find.text('mostrar'));
    await tester.pump();

    expect(find.text('Alteração salva'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
  });

  testWidgets('replaces a visible toast when shown again', (tester) async {
    var message = 'Primeira';

    await tester.pumpWidget(
      _host((context) => DelfosToast.show(context, message: message)),
    );

    await tester.tap(find.text('mostrar'));
    await tester.pump();
    expect(find.text('Primeira'), findsOneWidget);

    message = 'Segunda';
    await tester.tap(find.text('mostrar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Primeira'), findsNothing);
    expect(find.text('Segunda'), findsOneWidget);
  });
}
