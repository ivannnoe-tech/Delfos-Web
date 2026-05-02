import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_error.dart';
import '../data/repositories/data_catalog_repository.dart';
import '../domain/dashboard_definition.dart';
import '../domain/query_definition.dart';
import 'data_catalog_config_provider.dart';
import 'query_definition_readiness_provider.dart';

final dashboardDefinitionReadinessProvider =
    FutureProvider.family<DashboardDefinitionReadiness, DashboardDefinition>(
  (ref, definition) {
    final config = ref.watch(dataCatalogConfigProvider);
    if (!config.canReadCatalog) {
      throw AppError(
        type: AppErrorType.configurationIncomplete,
        message: config.missingMessage,
      );
    }

    return _loadReadiness(
      ref,
      tenantId: config.tenantId,
      definition: definition,
    );
  },
);

Future<DashboardDefinitionReadiness> _loadReadiness(
  Ref ref, {
  required String tenantId,
  required DashboardDefinition definition,
}) async {
  final declarations =
      definition.widgets.map(DashboardWidgetDeclaration.fromMap).toList();
  final queryIds = declarations
      .map((widget) => widget.queryDefinitionId)
      .whereType<String>()
      .where((id) => id.trim().isNotEmpty)
      .toSet();

  final queryStates = <String, _ResolvedQuery>{};
  for (final queryId in queryIds) {
    final query =
        await ref.watch(dataCatalogRepositoryProvider).fetchQueryDefinitionById(
              tenantId: tenantId,
              queryDefinitionId: queryId,
            );
    final readiness = await ref
        .watch(queryDefinitionReadinessProvider(query.datasetId).future);
    queryStates[queryId] = _ResolvedQuery(
      query: query,
      readiness: readiness,
    );
  }

  return DashboardDefinitionReadiness(
    definition: definition,
    widgets: [
      for (final declaration in declarations)
        DashboardWidgetReadiness(
          declaration: declaration,
          query: queryStates[declaration.queryDefinitionId]?.query,
          queryReadiness: queryStates[declaration.queryDefinitionId]?.readiness,
        ),
    ],
  );
}

class DashboardDefinitionReadiness {
  const DashboardDefinitionReadiness({
    required this.definition,
    required this.widgets,
  });

  final DashboardDefinition definition;
  final List<DashboardWidgetReadiness> widgets;

  int get sectionCount => definition.sections.length;

  int get widgetCount => widgets.length;

  int get widgetsWithQueryCount {
    return widgets.where((widget) => widget.hasQueryReference).length;
  }

  int get resolvedQueryCount {
    return widgets.where((widget) => widget.hasResolvedQuery).length;
  }

  int get queriesWithDatasetCount {
    return widgets.where((widget) => widget.hasResolvedDataset).length;
  }

  int get datasetsWithMappingsCount {
    return widgets.where((widget) => widget.mappingCount > 0).length;
  }

  int get totalMappingCount {
    return widgets.fold<int>(0, (sum, widget) => sum + widget.mappingCount);
  }

  int get incompleteMappingCount {
    return widgets.fold<int>(
      0,
      (sum, widget) => sum + widget.incompleteMappingCount,
    );
  }

  int get widgetsWithoutQueryCount => widgetCount - widgetsWithQueryCount;

  bool get hasSections => sectionCount > 0;

  bool get hasWidgets => widgetCount > 0;

  bool get hasIncompleteMappings => incompleteMappingCount > 0;
}

class DashboardWidgetDeclaration {
  const DashboardWidgetDeclaration({
    required this.widgetKey,
    required this.title,
    required this.type,
    required this.sectionKey,
    required this.queryDefinitionId,
  });

  factory DashboardWidgetDeclaration.fromMap(Map<String, Object?> value) {
    return DashboardWidgetDeclaration(
      widgetKey: _readString(value, const ['widgetKey', 'key', 'id']),
      title: _readString(value, const ['title', 'label', 'name']),
      type: _readString(value, const ['type', 'kind']),
      sectionKey: _readString(value, const ['sectionKey', 'sectionId']),
      queryDefinitionId: _readOptionalString(value, 'queryDefinitionId'),
    );
  }

  final String widgetKey;
  final String title;
  final String type;
  final String sectionKey;
  final String? queryDefinitionId;
}

class DashboardWidgetReadiness {
  const DashboardWidgetReadiness({
    required this.declaration,
    required this.query,
    required this.queryReadiness,
  });

  final DashboardWidgetDeclaration declaration;
  final QueryDefinition? query;
  final QueryDefinitionReadiness? queryReadiness;

  bool get hasQueryReference {
    return declaration.queryDefinitionId?.trim().isNotEmpty ?? false;
  }

  bool get hasResolvedQuery => query != null;

  bool get hasDatasetReference => query?.datasetId.trim().isNotEmpty ?? false;

  bool get hasResolvedDataset => queryReadiness?.hasResolvedDataset ?? false;

  String? get datasetKey => queryReadiness?.dataset?.datasetKey;

  int get mappingCount => queryReadiness?.mappings.length ?? 0;

  int get incompleteMappingCount => queryReadiness?.incompleteMappingCount ?? 0;
}

class _ResolvedQuery {
  const _ResolvedQuery({
    required this.query,
    required this.readiness,
  });

  final QueryDefinition query;
  final QueryDefinitionReadiness readiness;
}

String _readString(Map<String, Object?> value, List<String> keys) {
  for (final key in keys) {
    final item = value[key];
    if (item is String && item.trim().isNotEmpty) {
      return item.trim();
    }
  }
  return '';
}

String? _readOptionalString(Map<String, Object?> value, String key) {
  final item = value[key];
  if (item is String && item.trim().isNotEmpty) {
    return item.trim();
  }
  return null;
}
