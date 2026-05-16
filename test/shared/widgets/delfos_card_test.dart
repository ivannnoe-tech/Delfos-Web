import 'package:delfos_web/shared/widgets/delfos_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child) {
  return MaterialApp(home: Scaffold(body: child));
}

void main() {
  testWidgets('card renders its child content', (tester) async {
    await tester.pumpWidget(
      _host(
        const DelfosCard(child: Text('Conteúdo declarativo')),
      ),
    );

    expect(find.text('Conteúdo declarativo'), findsOneWidget);
  });

  testWidgets('card renders an optional title above the child',
      (tester) async {
    await tester.pumpWidget(
      _host(
        const DelfosCard(
          title: 'Resumo do dataset',
          child: Text('Linhas: 10'),
        ),
      ),
    );

    expect(find.text('Resumo do dataset'), findsOneWidget);
    expect(find.text('Linhas: 10'), findsOneWidget);
  });

  testWidgets('card renders an optional trailing widget', (tester) async {
    await tester.pumpWidget(
      _host(
        const DelfosCard(
          title: 'Com ação',
          trailing: Icon(Icons.more_vert),
          child: Text('Corpo'),
        ),
      ),
    );

    expect(find.byIcon(Icons.more_vert), findsOneWidget);
    expect(find.text('Com ação'), findsOneWidget);
  });

  testWidgets('card without title or trailing renders only the child',
      (tester) async {
    await tester.pumpWidget(
      _host(const DelfosCard(child: Text('Somente corpo'))),
    );

    expect(find.text('Somente corpo'), findsOneWidget);
    expect(find.byIcon(Icons.more_vert), findsNothing);
  });
}
