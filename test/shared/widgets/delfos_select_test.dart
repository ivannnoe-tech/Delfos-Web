import 'package:delfos_web/shared/widgets/delfos_select.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child, {Brightness brightness = Brightness.light}) {
  return MaterialApp(
    theme: ThemeData(brightness: brightness),
    home: Scaffold(body: child),
  );
}

const _options = [
  DelfosSelectOption(value: 'owner', label: 'Owner'),
  DelfosSelectOption(value: 'viewer', label: 'Viewer'),
];

void main() {
  testWidgets('select renders its label and current value', (tester) async {
    await tester.pumpWidget(
      _host(
        DelfosSelect<String>(
          label: 'Papel',
          options: _options,
          value: 'owner',
          onChanged: (_) {},
        ),
      ),
    );

    expect(find.text('Papel'), findsOneWidget);
    expect(find.text('Owner'), findsOneWidget);
  });

  testWidgets('select forwards onChanged when an option is picked',
      (tester) async {
    String? selected;

    await tester.pumpWidget(
      _host(
        DelfosSelect<String>(
          label: 'Papel',
          options: _options,
          value: 'owner',
          onChanged: (value) => selected = value,
        ),
      ),
    );

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Viewer').last);
    await tester.pumpAndSettle();

    expect(selected, 'viewer');
  });

  testWidgets('select shows error text', (tester) async {
    await tester.pumpWidget(
      _host(
        DelfosSelect<String>(
          label: 'Papel',
          options: _options,
          errorText: 'Selecione um papel',
          onChanged: (_) {},
        ),
      ),
    );

    expect(find.text('Selecione um papel'), findsOneWidget);
  });

  testWidgets('disabled select has a null onChanged', (tester) async {
    await tester.pumpWidget(
      _host(
        DelfosSelect<String>(
          label: 'Papel',
          options: _options,
          enabled: false,
          onChanged: (_) {},
        ),
      ),
    );

    final dropdown = tester.widget<DropdownButtonFormField<String>>(
      find.byType(DropdownButtonFormField<String>),
    );
    expect(dropdown.onChanged, isNull);
  });

  testWidgets('select renders in dark theme without crashing',
      (tester) async {
    await tester.pumpWidget(
      _host(
        DelfosSelect<String>(
          label: 'Papel',
          options: _options,
          value: 'viewer',
          onChanged: (_) {},
        ),
        brightness: Brightness.dark,
      ),
    );

    expect(find.text('Papel'), findsOneWidget);
  });
}
