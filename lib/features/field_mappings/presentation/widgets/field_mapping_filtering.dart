import '../../../../shared/widgets/delfos_widgets.dart';
import '../../domain/field_mapping.dart';

List<FieldMapping> filterFieldMappings({
  required List<FieldMapping> items,
  required String query,
  required String selectedDataset,
  required String selectedConnection,
  required String selectedStatus,
}) {
  return items.where((item) {
    final matchesSearch = matchesCatalogSearch(
      query: query,
      name: item.targetField,
      key:
          '${item.id} ${item.datasetKey} ${item.sourcePath} ${item.targetField}',
      tags: [
        item.targetType,
        item.status,
        if (item.connectionId != null) item.connectionId!,
        if (item.transform != null) item.transform!,
      ],
    );
    final matchesDataset =
        selectedDataset == allFilterValue || item.datasetKey == selectedDataset;
    final connectionValue = item.connectionId ?? 'sem connection';
    final matchesConnection = selectedConnection == allFilterValue ||
        connectionValue == selectedConnection;
    final matchesStatus =
        selectedStatus == allFilterValue || item.status == selectedStatus;

    return matchesSearch &&
        matchesDataset &&
        matchesConnection &&
        matchesStatus;
  }).toList(growable: false);
}

FieldMapping? selectedFieldMapping(
  List<FieldMapping> items, {
  required String? selectedId,
  required bool implicitSelection,
}) {
  if (items.isEmpty) {
    return null;
  }

  for (final item in items) {
    if (item.id == selectedId) {
      return item;
    }
  }

  if (!implicitSelection) {
    return null;
  }

  return items.first;
}
