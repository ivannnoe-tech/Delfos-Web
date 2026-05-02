import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_error.dart';
import '../../domain/dashboard_definition.dart';
import '../../domain/dashboard_preview_result.dart';
import '../../domain/dataset.dart';
import '../../domain/query_definition.dart';
import '../../domain/query_preview_result.dart';
import '../clients/data_catalog_client.dart';
import '../mappers/data_catalog_mappers.dart';

final dataCatalogClientProvider = Provider<DataCatalogClient>((ref) {
  return DataCatalogClient(ref.watch(apiClientProvider));
});

final dataCatalogRepositoryProvider = Provider<DataCatalogRepository>((ref) {
  return DataCatalogRepository(ref.watch(dataCatalogClientProvider));
});

class DataCatalogRepository {
  const DataCatalogRepository(this._client);

  final DataCatalogClient _client;

  Future<List<Dataset>> fetchDatasets({required String tenantId}) async {
    try {
      final response = await _client.fetchDatasets(tenantId: tenantId);
      return response.items
          .map((dto) => dto.toDomain())
          .toList(growable: false);
    } catch (error) {
      throw mapDioError(error);
    }
  }

  Future<Dataset> fetchDatasetById({
    required String tenantId,
    required String datasetId,
  }) async {
    try {
      final dto = await _client.fetchDatasetById(
        tenantId: tenantId,
        datasetId: datasetId,
      );
      return dto.toDomain();
    } catch (error) {
      throw mapDioError(error);
    }
  }

  Future<List<QueryDefinition>> fetchQueryDefinitions({
    required String tenantId,
  }) async {
    try {
      final response = await _client.fetchQueryDefinitions(tenantId: tenantId);
      return response.items
          .map((dto) => dto.toDomain())
          .toList(growable: false);
    } catch (error) {
      throw mapDioError(error);
    }
  }

  Future<QueryDefinition> fetchQueryDefinitionById({
    required String tenantId,
    required String queryDefinitionId,
  }) async {
    try {
      final dto = await _client.fetchQueryDefinitionById(
        tenantId: tenantId,
        queryDefinitionId: queryDefinitionId,
      );
      return dto.toDomain();
    } catch (error) {
      throw mapDioError(error);
    }
  }

  Future<List<DashboardDefinition>> fetchDashboardDefinitions({
    required String tenantId,
  }) async {
    try {
      final response = await _client.fetchDashboardDefinitions(
        tenantId: tenantId,
      );
      return response.items
          .map((dto) => dto.toDomain())
          .toList(growable: false);
    } catch (error) {
      throw mapDioError(error);
    }
  }

  Future<QueryPreviewResult> previewQuery({
    required String tenantId,
    required String queryDefinitionId,
    int? rowLimit,
  }) async {
    try {
      final dto = await _client.fetchQueryPreview(
        tenantId: tenantId,
        queryDefinitionId: queryDefinitionId,
        rowLimit: rowLimit,
      );
      return dto.toDomain();
    } catch (error) {
      throw mapDioError(error);
    }
  }

  Future<DashboardPreviewResult> previewDashboard({
    required String tenantId,
    required String dashboardDefinitionId,
    int? rowLimitPerWidget,
  }) async {
    try {
      final dto = await _client.fetchDashboardPreview(
        tenantId: tenantId,
        dashboardDefinitionId: dashboardDefinitionId,
        rowLimitPerWidget: rowLimitPerWidget,
      );
      return dto.toDomain();
    } catch (error) {
      throw mapDioError(error);
    }
  }
}
