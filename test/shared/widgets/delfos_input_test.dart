import 'package:delfos_web/shared/widgets/delfos_input.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child, {Brightness brightness = Brightness.light}) {
  return MaterialApp(
    theme: ThemeData(brightness: brightness),
    home: Scaffold(body: child),
  );
}

void main() {
  testWidgets('input renders its label and forwards onChanged',
      (tester) async {
    String? changed;

    await tester.pumpWidget(
      _host(
        DelfosInput(
          label: 'Nome do dataset',
          onChanged: (value) => changed = value,
        ),
      ),
    );

    expect(find.text('Nome do dataset'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'orders');
    expect(changed, 'orders');
  });

  testWidgets('input renders helper text when there is no error',
      (tester) async {
    await tester.pumpWidget(
      _host(
        const DelfosInput(
          label: 'Chave',
          helperText: 'Use letras minúsculas.',
        ),
      ),
    );

    expect(find.text('Use letras minúsculas.'), findsOneWidget);
  });

  testWidgets('input shows error text and suppresses helper text',
      (tester) async {
    await tester.pumpWidget(
      _host(
        const DelfosInput(
          label: 'Chave',
          helperText: 'Texto auxiliar',
          errorText: 'Campo obrigatório',
        ),
      ),
    );

    expect(find.text('Campo obrigatório'), findsOneWidget);
    expect(find.text('Texto auxiliar'), findsNothing);
  });

  testWidgets('disabled input does not accept input', (tester) async {
    await tester.pumpWidget(
      _host(const DelfosInput(label: 'Bloqueado', enabled: false)),
    );

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.enabled, isFalse);
  });

  testWidgets('input does not render secret or admin-key text',
      (tester) async {
    await tester.pumpWidget(
      _host(const DelfosInput(label: 'Nome', hintText: 'Informe o nome')),
    );

    expect(find.textContaining('admin-key'), findsNothing);
    expect(find.textContaining('DELFOS_ADMIN_KEY'), findsNothing);
    expect(find.textContaining('secret'), findsNothing);
  });

  testWidgets('input renders in dark theme without crashing', (tester) async {
    await tester.pumpWidget(
      _host(
        const DelfosInput(label: 'Nome'),
        brightness: Brightness.dark,
      ),
    );

    expect(find.text('Nome'), findsOneWidget);
  });
}
