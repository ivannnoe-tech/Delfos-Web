import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/api_status/presentation/api_status_page.dart';
import '../../features/connections/presentation/connections_page.dart';
import '../../features/credentials/presentation/credentials_page.dart';
import '../../features/data_catalog/presentation/dashboard_definition_preview_page.dart';
import '../../features/data_catalog/presentation/dashboard_definitions_page.dart';
import '../../features/data_catalog/presentation/datasets_page.dart';
import '../../features/data_catalog/presentation/query_definitions_page.dart';
import '../../features/field_mappings/presentation/field_mappings_page.dart';
import '../../features/home/presentation/home_page.dart';
import '../../features/report_definitions/presentation/report_definitions_page.dart';
import '../../features/runtime/presentation/execution_requests_page.dart';
import '../../features/semantic_models/presentation/semantic_models_page.dart';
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
          GoRoute(
            name: AppRoutes.datasets.name,
            path: AppRoutes.datasets.path,
            builder: (context, state) => const DatasetsPage(),
          ),
          GoRoute(
            name: AppRoutes.connections.name,
            path: AppRoutes.connections.path,
            builder: (context, state) => const ConnectionsPage(),
          ),
          GoRoute(
            name: AppRoutes.credentials.name,
            path: AppRoutes.credentials.path,
            builder: (context, state) => const CredentialsPage(),
          ),
          GoRoute(
            name: AppRoutes.fieldMappings.name,
            path: AppRoutes.fieldMappings.path,
            builder: (context, state) => const FieldMappingsPage(),
          ),
          GoRoute(
            name: AppRoutes.queryDefinitions.name,
            path: AppRoutes.queryDefinitions.path,
            builder: (context, state) => const QueryDefinitionsPage(),
          ),
          GoRoute(
            name: AppRoutes.dashboardDefinitions.name,
            path: AppRoutes.dashboardDefinitions.path,
            builder: (context, state) => const DashboardDefinitionsPage(),
          ),
          GoRoute(
            name: AppRoutes.reportDefinitions.name,
            path: AppRoutes.reportDefinitions.path,
            builder: (context, state) => const ReportDefinitionsPage(),
          ),
          GoRoute(
            name: AppRoutes.semanticModels.name,
            path: AppRoutes.semanticModels.path,
            builder: (context, state) => const SemanticModelsPage(),
          ),
          GoRoute(
            name: AppRoutes.executionRequests.name,
            path: AppRoutes.executionRequests.path,
            builder: (context, state) => const ExecutionRequestsPage(),
          ),
          GoRoute(
            name: AppRoutes.dashboardDefinitionPreview.name,
            path: AppRoutes.dashboardDefinitionPreview.path,
            builder: (context, state) {
              return DashboardDefinitionPreviewPage(
                dashboardDefinitionId:
                    state.pathParameters['dashboardDefinitionId'] ?? '',
              );
            },
          ),
        ],
      ),
    ],
  );
});
