import 'package:delfos_web/shared/widgets/delfos_states.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child) {
  return MaterialApp(home: Scaffold(body: child));
}

void main() {
  testWidgets('loading state shows a progress indicator and message',
      (tester) async {
    await tester.pumpWidget(
      _host(const DelfosLoadingState(message: 'Carregando datasets')),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Carregando datasets'), findsOneWidget);
  });

  testWidgets('loading state uses the default message when none is provided',
      (tester) async {
    await tester.pumpWidget(_host(const DelfosLoadingState()));

    expect(find.text('Carregando informações'), findsOneWidget);
  });

  testWidgets('empty state renders the title and optional description',
      (tester) async {
    await tester.pumpWidget(
      _host(
        const DelfosEmptyState(
          title: 'Nenhum dataset encontrado',
          description: 'Ajuste os filtros aplicados.',
        ),
      ),
    );

    expect(find.text('Nenhum dataset encontrado'), findsOneWidget);
    expect(find.text('Ajuste os filtros aplicados.'), findsOneWidget);
  });

  testWidgets('empty state omits description when not provided',
      (tester) async {
    await tester.pumpWidget(
      _host(const DelfosEmptyState(title: 'Sem resultados')),
    );

    expect(find.text('Sem resultados'), findsOneWidget);
    expect(find.byIcon(Icons.inbox_outlined), findsOneWidget);
  });

  testWidgets('permission state communicates the access restriction',
      (tester) async {
    await tester.pumpWidget(_host(const DelfosPermissionState()));

    expect(find.byIcon(Icons.lock_outline), findsOneWidget);
    expect(find.text('Acesso indisponível'), findsOneWidget);
    expect(
      find.textContaining('não possui permissão'),
      findsOneWidget,
    );
  });

  testWidgets('configuration state uses default and custom descriptions',
      (tester) async {
    await tester.pumpWidget(_host(const DelfosConfigurationState()));

    expect(find.text('Configuração incompleta'), findsOneWidget);
    expect(find.byIcon(Icons.tune_outlined), findsOneWidget);
    expect(
      find.textContaining('Revise a configuração necessária'),
      findsOneWidget,
    );

    await tester.pumpWidget(
      _host(
        const DelfosConfigurationState(
          description: 'Informe DELFOS_ADMIN_KEY para continuar.',
        ),
      ),
    );

    expect(
      find.text('Informe DELFOS_ADMIN_KEY para continuar.'),
      findsOneWidget,
    );
  });

  testWidgets('error state without onRetry does not render the retry action',
      (tester) async {
    await tester.pumpWidget(
      _host(
        const DelfosErrorState(
          title: 'Falha ao carregar',
          description: 'Erro inesperado.',
        ),
      ),
    );

    expect(find.text('Falha ao carregar'), findsOneWidget);
    expect(find.text('Tentar novamente'), findsNothing);
  });

  testWidgets('error state renders correlation id when provided',
      (tester) async {
    await tester.pumpWidget(
      _host(
        const DelfosErrorState(
          title: 'Falha ao carregar',
          requestId: 'req-9',
          correlationId: 'corr-9',
        ),
      ),
    );

    expect(find.textContaining('req-9'), findsOneWidget);
    expect(find.textContaining('corr-9'), findsOneWidget);
  });

  testWidgets('success state renders title, description and optional action',
      (tester) async {
    var continued = false;

    await tester.pumpWidget(
      _host(
        DelfosSuccessState(
          title: 'Credencial criada',
          description: 'A credencial protegida foi registrada.',
          action: TextButton(
            onPressed: () => continued = true,
            child: const Text('Continuar'),
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
    expect(find.text('Credencial criada'), findsOneWidget);
    expect(
      find.text('A credencial protegida foi registrada.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Continuar'));
    expect(continued, isTrue);
  });

  testWidgets('canonical states adapt to dark theme without crashing',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: const Scaffold(body: DelfosPermissionState()),
      ),
    );

    expect(find.text('Acesso indisponível'), findsOneWidget);
  });
}
