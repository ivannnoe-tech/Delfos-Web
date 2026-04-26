class AppRoutes {
  const AppRoutes._();

  static const home = AppRoute(name: 'home', path: '/');
  static const apiStatus = AppRoute(name: 'api-status', path: '/status/api');
}

class AppRoute {
  const AppRoute({
    required this.name,
    required this.path,
  });

  final String name;
  final String path;
}
