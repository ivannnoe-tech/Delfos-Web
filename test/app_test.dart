import 'package:delfos_web/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders the initial technical shell', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: DelfosApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Base técnica'), findsOneWidget);
    expect(find.text('Ver status da API'), findsOneWidget);
  });
}
