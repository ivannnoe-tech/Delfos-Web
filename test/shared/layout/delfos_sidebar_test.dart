import 'package:delfos_web/core/router/routes.dart';
import 'package:delfos_web/shared/layout/delfos_sidebar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

GoRouter _routerWith(Widget sidebar) {
  return GoRouter(
    initialLocation: AppRoutes.home.path,
    routes: [
      ShellRoute(
        builder: (context, state, child) => Scaffold(
          body: Row(children: [sidebar, Expanded(child: child)]),
        ),
        routes: [
          for (final route in <AppRoute>[
            AppRoutes.home,
            AppRoutes.apiStatus,
            AppRoutes.connections,
            AppRoutes.credentials,
            AppRoutes.fieldMappings,
            AppRoutes.datasets,
            AppRoutes.queryDefinitions,
            AppRoutes.dashboardDefinitions,
            AppRoutes.reportDefinitions,
            AppRoutes.executionRequests,
          ])
            GoRoute(
              name: route.name,
              path: route.path,
              builder: (context, state) => Text('page:${route.name}'),
            ),
        ],
      ),
    ],
  );
}

/// Gives the test surface enough height to lay out every sidebar item.
/// The expanded sidebar uses a lazy [ListView]; the default 800x600 test
/// viewport leaves the last entries unbuilt, so widen the window instead.
void _useTallSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1280, 2000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  testWidgets('expanded sidebar lists every foundation navigation item',
      (tester) async {
    _useTallSurface(tester);

    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: _routerWith(
          DelfosSidebar(collapsed: false, onToggle: () {}),
        ),
      ),
    );
    await tester.pumpAndSettle();

    for (final label in const [
      'Início',
      'Status da API',
      'Fontes',
      'Credenciais',
      'De-Para',
      'Datasets',
      'Queries',
      'Dashboards',
      'Relatórios',
      'Execuções',
    ]) {
      expect(find.text(label), findsOneWidget, reason: 'missing item $label');
    }
  });

  testWidgets('tapping a sidebar item navigates via go_router',
      (tester) async {
    _useTallSurface(tester);

    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: _routerWith(
          DelfosSidebar(collapsed: false, onToggle: () {}),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Relatórios'));
    await tester.pumpAndSettle();

    expect(find.text('page:report-definitions'), findsOneWidget);
  });

  testWidgets('expanded sidebar renders the session footer card',
      (tester) async {
    _useTallSurface(tester);

    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: _routerWith(
          DelfosSidebar(collapsed: false, onToggle: () {}),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sessão local'), findsOneWidget);
  });

  testWidgets('expanded sidebar exposes the collapse toggle action',
      (tester) async {
    _useTallSurface(tester);
    var toggled = false;

    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: _routerWith(
          DelfosSidebar(collapsed: false, onToggle: () => toggled = true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Recolher navegação'));
    await tester.pump();

    expect(toggled, isTrue);
  });

  testWidgets('sidebar renders in dark theme without crashing',
      (tester) async {
    _useTallSurface(tester);

    await tester.pumpWidget(
      MaterialApp.router(
        theme: ThemeData.dark(),
        routerConfig: _routerWith(
          DelfosSidebar(collapsed: false, onToggle: () {}),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Foundation navigation stays intact under the dark theme.
    expect(find.text('Início'), findsOneWidget);
    expect(find.text('Execuções'), findsOneWidget);
    expect(find.text('Sessão local'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('active sidebar item exposes a selected semantics flag',
      (tester) async {
    _useTallSurface(tester);

    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: _routerWith(
          DelfosSidebar(collapsed: false, onToggle: () {}),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // The initial route is home: exactly one sidebar entry must announce a
    // selected state to assistive technology (the sidebar is canvas-painted
    // otherwise). The explicit Semantics nodes carry button + selected.
    Iterable<Semantics> sidebarSemantics() => tester
        .widgetList<Semantics>(find.byType(Semantics))
        .where((s) => s.properties.button == true);

    final selectedEntries = sidebarSemantics()
        .where((s) => s.properties.selected == true)
        .toList();
    expect(
      selectedEntries.length,
      1,
      reason: 'exactly one nav entry should be flagged selected',
    );
    expect(selectedEntries.single.properties.label, 'Início');

    // Non-active entries expose a button but no selected flag.
    final unselected = sidebarSemantics()
        .where((s) => s.properties.label == 'Relatórios')
        .toList();
    expect(unselected, isNotEmpty);
    expect(unselected.single.properties.selected, isNot(true));
  });
}
