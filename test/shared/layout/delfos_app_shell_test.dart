import 'package:delfos_web/core/router/routes.dart';
import 'package:delfos_web/shared/layout/delfos_app_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

/// Routes the sidebar links to — every one must resolve so navigation works.
const _shellRoutes = <AppRoute>[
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
];

GoRouter _router() {
  return GoRouter(
    initialLocation: AppRoutes.home.path,
    routes: [
      ShellRoute(
        builder: (context, state, child) => DelfosAppShell(child: child),
        routes: [
          for (final route in _shellRoutes)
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

/// Wide viewport, tall enough for the lazy sidebar [ListView] to build
/// every entry.
void _useWideSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1400, 2000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void _useCompactSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(700, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  testWidgets('wide shell renders sidebar, topbar and content', (tester) async {
    _useWideSurface(tester);

    await tester.pumpWidget(
      ProviderScope(child: MaterialApp.router(routerConfig: _router())),
    );
    await tester.pumpAndSettle();

    // Sidebar brand, topbar environment pill and the routed content.
    expect(find.text('Delfos Analytics'), findsOneWidget);
    expect(find.text('Local'), findsOneWidget);
    expect(find.text('page:home'), findsOneWidget);
    expect(find.text('Relatórios'), findsOneWidget);

    // Topbar reference chrome: breadcrumbs, visual search.
    expect(find.text('Workspace'), findsOneWidget);
    expect(find.text('Buscar na plataforma…'), findsOneWidget);

    // Sidebar footer session card.
    expect(find.text('Sessão local'), findsOneWidget);
  });

  testWidgets('selected sidebar item navigates within the shell',
      (tester) async {
    _useWideSurface(tester);

    await tester.pumpWidget(
      ProviderScope(child: MaterialApp.router(routerConfig: _router())),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Relatórios'));
    await tester.pumpAndSettle();

    expect(find.text('page:report-definitions'), findsOneWidget);
  });

  testWidgets('compact shell opens the sidebar through the drawer',
      (tester) async {
    _useCompactSurface(tester);

    await tester.pumpWidget(
      ProviderScope(child: MaterialApp.router(routerConfig: _router())),
    );
    await tester.pumpAndSettle();

    // Drawer is closed: the topbar exposes the menu toggle.
    expect(find.byTooltip('Abrir navegação'), findsOneWidget);

    await tester.tap(find.byTooltip('Abrir navegação'));
    await tester.pumpAndSettle();

    expect(find.text('Início'), findsOneWidget);
    expect(find.text('Execuções'), findsOneWidget);
  });

  testWidgets('shell never renders the admin key or a raw secret',
      (tester) async {
    _useWideSurface(tester);

    await tester.pumpWidget(
      ProviderScope(child: MaterialApp.router(routerConfig: _router())),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('x-delfos-admin-key'), findsNothing);
    expect(find.textContaining('admin-key'), findsNothing);
    expect(find.textContaining('Bearer '), findsNothing);
  });
}
