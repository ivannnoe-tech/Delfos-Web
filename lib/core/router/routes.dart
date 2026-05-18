class AppRoutes {
  const AppRoutes._();

  static const home = AppRoute(name: 'home', path: '/');
  static const apiStatus = AppRoute(name: 'api-status', path: '/status/api');
  static const datasets = AppRoute(
    name: 'datasets',
    path: '/catalog/datasets',
  );
  static const connections = AppRoute(
    name: 'connections',
    path: '/catalog/connections',
  );
  static const credentials = AppRoute(
    name: 'credentials',
    path: '/catalog/credentials',
  );
  static const fieldMappings = AppRoute(
    name: 'field-mappings',
    path: '/catalog/field-mappings',
  );
  static const queryDefinitions = AppRoute(
    name: 'query-definitions',
    path: '/catalog/query-definitions',
  );
  static const dashboardDefinitions = AppRoute(
    name: 'dashboard-definitions',
    path: '/catalog/dashboard-definitions',
  );
  static const reportDefinitions = AppRoute(
    name: 'report-definitions',
    path: '/catalog/report-definitions',
  );
  static const semanticModels = AppRoute(
    name: 'semantic-models',
    path: '/catalog/semantic-models',
  );
  static const executionRequests = AppRoute(
    name: 'runtime-execution-requests',
    path: '/runtime/execution-requests',
  );
  static const dashboardDefinitionPreview = AppRoute(
    name: 'dashboard-definition-preview',
    path: '/catalog/dashboard-definitions/:dashboardDefinitionId/preview',
  );

  static String dashboardDefinitionPreviewPath(String dashboardDefinitionId) {
    return '/catalog/dashboard-definitions/$dashboardDefinitionId/preview';
  }
}

class AppRoute {
  const AppRoute({
    required this.name,
    required this.path,
  });

  final String name;
  final String path;
}
