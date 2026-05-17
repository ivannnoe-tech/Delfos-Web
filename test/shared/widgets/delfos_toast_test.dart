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

Future<void> _tap(WidgetTester tester) async {
  await tester.tap(find.text('mostrar'));
  await tester.pump();
  // Let the floating SnackBar finish its entry animation so its content is
  // laid out and hit-testable.
  await tester.pump(const Duration(milliseconds: 400));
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

    await _tap(tester);

    expect(find.text('Alteração salva'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
  });

  testWidgets('showSuccess renders the success icon', (tester) async {
    await tester.pumpWidget(
      _host(
        (context) => DelfosToast.showSuccess(
          context,
          message: 'Operação concluída',
        ),
      ),
    );

    await _tap(tester);

    expect(find.text('Operação concluída'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
  });

  testWidgets('showInfo renders the info icon', (tester) async {
    await tester.pumpWidget(
      _host(
        (context) => DelfosToast.showInfo(context, message: 'Aviso geral'),
      ),
    );

    await _tap(tester);

    expect(find.text('Aviso geral'), findsOneWidget);
    expect(find.byIcon(Icons.info_outline), findsOneWidget);
  });

  testWidgets('showWarning renders the warning icon', (tester) async {
    await tester.pumpWidget(
      _host(
        (context) => DelfosToast.showWarning(
          context,
          message: 'Reveja a configuração',
        ),
      ),
    );

    await _tap(tester);

    expect(find.text('Reveja a configuração'), findsOneWidget);
    expect(find.byIcon(Icons.warning_amber_outlined), findsOneWidget);
  });

  testWidgets('showError renders the error icon', (tester) async {
    await tester.pumpWidget(
      _host(
        (context) => DelfosToast.showError(
          context,
          message: 'Não foi possível salvar',
        ),
      ),
    );

    await _tap(tester);

    expect(find.text('Não foi possível salvar'), findsOneWidget);
    expect(find.byIcon(Icons.error_outline), findsOneWidget);
  });

  testWidgets('renders an optional title above the message', (tester) async {
    await tester.pumpWidget(
      _host(
        (context) => DelfosToast.showSuccess(
          context,
          title: 'Sucesso',
          message: 'A credencial foi registrada.',
        ),
      ),
    );

    await _tap(tester);

    expect(find.text('Sucesso'), findsOneWidget);
    expect(find.text('A credencial foi registrada.'), findsOneWidget);
  });

  testWidgets('runs the optional action callback', (tester) async {
    var triggered = false;

    await tester.pumpWidget(
      _host(
        (context) => DelfosToast.showInfo(
          context,
          message: 'Item arquivado',
          actionLabel: 'Desfazer',
          onAction: () => triggered = true,
        ),
      ),
    );

    await _tap(tester);
    await tester.tap(find.text('Desfazer'));
    await tester.pump();

    expect(triggered, isTrue);
  });

  testWidgets('renders a close button that dismisses the toast',
      (tester) async {
    await tester.pumpWidget(
      _host(
        (context) => DelfosToast.showInfo(context, message: 'Pode fechar isto'),
      ),
    );

    await _tap(tester);
    expect(find.text('Pode fechar isto'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    expect(find.text('Pode fechar isto'), findsNothing);
  });

  testWidgets('replaces a visible toast when shown again', (tester) async {
    var message = 'Primeira';

    await tester.pumpWidget(
      _host((context) => DelfosToast.show(context, message: message)),
    );

    await _tap(tester);
    expect(find.text('Primeira'), findsOneWidget);

    message = 'Segunda';
    await _tap(tester);
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Primeira'), findsNothing);
    expect(find.text('Segunda'), findsOneWidget);
  });

  testWidgets('renders only the message it is given — no secret injection',
      (tester) async {
    // The toast must never surface secrets; it renders verbatim what the
    // caller passes. Callers are responsible for sanitization, and the
    // widget itself adds no admin key / token / connection string.
    const safeMessage = 'Não foi possível salvar a configuração.';

    await tester.pumpWidget(
      _host(
        (context) => DelfosToast.showError(context, message: safeMessage),
      ),
    );

    await _tap(tester);

    expect(find.text(safeMessage), findsOneWidget);
    expect(find.textContaining('admin-key'), findsNothing);
    expect(find.textContaining('Bearer '), findsNothing);
    expect(find.textContaining('password'), findsNothing);
    expect(find.textContaining('mongodb://'), findsNothing);
    expect(find.textContaining('DELFOS_ADMIN_KEY'), findsNothing);
  });

  testWidgets('toast is exposed as a live region for assistive tech',
      (tester) async {
    final handle = tester.ensureSemantics();

    await tester.pumpWidget(
      _host(
        (context) => DelfosToast.showInfo(
          context,
          message: 'Atualização aplicada',
        ),
      ),
    );

    await _tap(tester);

    expect(
      tester.getSemantics(find.text('Atualização aplicada')),
      isSemantics(isLiveRegion: true),
      reason: 'transient feedback should be announced as a live region',
    );
    handle.dispose();
  });

  testWidgets('toast close button exposes an accessible tooltip',
      (tester) async {
    await tester.pumpWidget(
      _host(
        (context) => DelfosToast.showInfo(context, message: 'Pode fechar'),
      ),
    );

    await _tap(tester);

    // The dismiss affordance is a real IconButton named for assistive tech;
    // a non-empty tooltip is what screen readers announce.
    final closeButton = tester.widget<IconButton>(
      find.ancestor(
        of: find.byIcon(Icons.close),
        matching: find.byType(IconButton),
      ),
    );
    expect(closeButton.tooltip, 'Fechar');
    expect(closeButton.onPressed, isNotNull);
  });

  testWidgets('adapts to the dark theme without crashing', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: ElevatedButton(
                onPressed: () => DelfosToast.showWarning(
                  context,
                  message: 'Aviso em tema escuro',
                ),
                child: const Text('mostrar'),
              ),
            ),
          ),
        ),
      ),
    );

    await _tap(tester);

    expect(find.text('Aviso em tema escuro'), findsOneWidget);
  });
}
