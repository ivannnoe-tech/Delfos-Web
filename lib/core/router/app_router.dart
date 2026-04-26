import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/api_status/presentation/api_status_page.dart';
import '../../features/home/presentation/home_page.dart';
import '../../shared/layout/delfos_app_shell.dart';
import 'guards.dart';
import 'routes.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.home.path,
    redirect: (_, state) => AppRouteGuards.publicOnly(state),
    routes: [
      ShellRoute(
        builder: (context, state, child) {
          return DelfosAppShell(child: child);
        },
        routes: [
          GoRoute(
            name: AppRoutes.home.name,
            path: AppRoutes.home.path,
            builder: (context, state) => const HomePage(),
          ),
          GoRoute(
            name: AppRoutes.apiStatus.name,
            path: AppRoutes.apiStatus.path,
            builder: (context, state) => const ApiStatusPage(),
          ),
        ],
      ),
    ],
  );
});
