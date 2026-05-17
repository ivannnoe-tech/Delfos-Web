import 'package:delfos_web/app.dart';
import 'package:delfos_web/core/router/routes.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('exposes report definitions route contract', () {
    expect(AppRoutes.reportDefinitions.path, '/catalog/report-definitions');
  });

  test('exposes execution requests route contract', () {
    expect(AppRoutes.executionRequests.path, '/runtime/execution-requests');
  });

  testWidgets('renders the initial technical shell', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1280, 900);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const ProviderScope(
        child: DelfosApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Catálogo Analítico'), findsOneWidget);
    expect(find.text('Status da API'), findsAtLeast(1));
    expect(find.text('Execuções'), findsOneWidget);
    expect(find.text('Relatórios'), findsAtLeast(1));
  });
}
