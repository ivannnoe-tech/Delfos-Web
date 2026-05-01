import '../../../../shared/widgets/delfos_widgets.dart';
import '../../domain/credential.dart';

List<Credential> filterCredentials({
  required List<Credential> items,
  required String query,
  required String selectedStatus,
  required String selectedType,
  required String selectedProvider,
}) {
  return items.where((item) {
    final matchesSearch = matchesCatalogSearch(
      query: query,
      name: item.name,
      key: '${item.id} ${item.credentialRef} ${item.type} ${item.safeProvider}',
      tags: [
        item.status,
        if (item.connectionId != null) item.connectionId!,
      ],
    );
    final matchesStatus =
        selectedStatus == allFilterValue || item.status == selectedStatus;
    final matchesType =
        selectedType == allFilterValue || item.type == selectedType;
    final matchesProvider = selectedProvider == allFilterValue ||
        item.safeProvider == selectedProvider;

    return matchesSearch && matchesStatus && matchesType && matchesProvider;
  }).toList(growable: false);
}

Credential? selectedCredential(
  List<Credential> items, {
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
