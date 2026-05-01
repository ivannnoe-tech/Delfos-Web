import '../../../../shared/widgets/delfos_widgets.dart';
import '../../domain/connection.dart';

List<Connection> filterConnections({
  required List<Connection> items,
  required String query,
  required String selectedStatus,
  required String selectedType,
  required String selectedAuthType,
}) {
  return items.where((item) {
    final matchesSearch = matchesCatalogSearch(
      query: query,
      name: item.name,
      key: '${item.id} ${item.provider} ${item.type} ${item.authType}',
      tags: [
        item.sourceType,
        if (item.description != null) item.description!,
        if (item.environment != null) item.environment!,
      ],
    );
    final matchesStatus =
        selectedStatus == allFilterValue || item.status == selectedStatus;
    final matchesType =
        selectedType == allFilterValue || item.type == selectedType;
    final matchesAuth =
        selectedAuthType == allFilterValue || item.authType == selectedAuthType;

    return matchesSearch && matchesStatus && matchesType && matchesAuth;
  }).toList(growable: false);
}

Connection? selectedConnection(
  List<Connection> items, {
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
