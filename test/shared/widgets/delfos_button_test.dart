import 'package:delfos_web/shared/widgets/delfos_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child) {
  return MaterialApp(home: Scaffold(body: Center(child: child)));
}

void main() {
  testWidgets('button fires onPressed when tapped', (tester) async {
    var taps = 0;

    await tester.pumpWidget(
      _host(
        DelfosButton(
          label: 'Salvar',
          onPressed: () => taps++,
        ),
      ),
    );

    expect(find.text('Salvar'), findsOneWidget);

    await tester.tap(find.text('Salvar'));
    await tester.pump();

    expect(taps, 1);
  });

  testWidgets('button with null onPressed is disabled and does not fire',
      (tester) async {
    await tester.pumpWidget(
      _host(
        const DelfosButton(
          label: 'Indisponível',
          onPressed: null,
        ),
      ),
    );

    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
  });

  testWidgets('loading button suppresses onPressed and shows a spinner',
      (tester) async {
    var taps = 0;

    await tester.pumpWidget(
      _host(
        DelfosButton(
          label: 'Enviando',
          isLoading: true,
          onPressed: () => taps++,
        ),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
    expect(taps, 0);
  });

  testWidgets('button renders an icon when provided', (tester) async {
    await tester.pumpWidget(
      _host(
        DelfosButton(
          label: 'Atualizar',
          icon: Icons.refresh,
          onPressed: () {},
        ),
      ),
    );

    expect(find.byIcon(Icons.refresh), findsOneWidget);
    expect(find.text('Atualizar'), findsOneWidget);
  });

  testWidgets('variants map to the expected base button widgets',
      (tester) async {
    await tester.pumpWidget(
      _host(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DelfosButton(
              label: 'Primary',
              variant: DelfosButtonVariant.primary,
              onPressed: () {},
            ),
            DelfosButton(
              label: 'Secondary',
              variant: DelfosButtonVariant.secondary,
              onPressed: () {},
            ),
            DelfosButton(
              label: 'Ghost',
              variant: DelfosButtonVariant.ghost,
              onPressed: () {},
            ),
            DelfosButton(
              label: 'Destructive',
              variant: DelfosButtonVariant.destructive,
              onPressed: () {},
            ),
          ],
        ),
      ),
    );

    // primary and destructive build FilledButton; secondary builds
    // OutlinedButton; ghost builds TextButton.
    expect(find.byType(FilledButton), findsNWidgets(2));
    expect(find.byType(OutlinedButton), findsOneWidget);
    expect(find.byType(TextButton), findsOneWidget);
  });

  testWidgets('primary variant darkens its fill on hover/focus/press',
      (tester) async {
    await tester.pumpWidget(
      _host(DelfosButton(label: 'Salvar', onPressed: () {})),
    );

    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    final background = button.style?.backgroundColor;
    expect(background, isNotNull);

    final resting = background!.resolve(<WidgetState>{});
    final hovered = background.resolve(<WidgetState>{WidgetState.hovered});
    expect(resting, isNotNull);
    expect(hovered, isNotNull);
    expect(
      hovered,
      isNot(resting),
      reason: 'hovered fill should differ from the resting fill',
    );
  });
}
