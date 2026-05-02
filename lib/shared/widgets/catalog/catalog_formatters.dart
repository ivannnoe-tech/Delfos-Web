import '../../../core/security/sensitive_values.dart';
import 'catalog_detail_components.dart';
import 'catalog_models.dart';

const allFilterValue = '__all__';

CatalogBadgeTone statusTone(String status) {
  return switch (status.toLowerCase()) {
    'active' => CatalogBadgeTone.success,
    'draft' => CatalogBadgeTone.warning,
    'inactive' => CatalogBadgeTone.neutral,
    'archived' || 'revoked' => CatalogBadgeTone.danger,
    _ => CatalogBadgeTone.neutral,
  };
}

CatalogBadgeTone typeTone(String value) {
  return switch (value.toLowerCase()) {
    'api' || 'metric' || 'grid' || 'tenant' => CatalogBadgeTone.primary,
    'table' || 'database' || 'private' => CatalogBadgeTone.info,
    'manual' || 'computed' || 'declared' => CatalogBadgeTone.success,
    'dynamic' || 'custom' || 'public' => CatalogBadgeTone.warning,
    _ => CatalogBadgeTone.neutral,
  };
}

String displayValue(Object? value) => formatCatalogValue(value);

String countLabel(int count, String singular, String plural) {
  return count == 1 ? '1 $singular' : '$count $plural';
}

bool matchesCatalogSearch({
  required String query,
  required String name,
  required String key,
  required List<String> tags,
}) {
  final normalized = query.trim().toLowerCase();
  if (normalized.isEmpty) {
    return true;
  }

  final haystack = [
    name,
    key,
    ...tags,
  ].join(' ').toLowerCase();

  return haystack.contains(normalized);
}

List<String> safeCatalogTags(List<String> values) {
  return values
      .map(sanitizeDeclarativeText)
      .where((value) => value != '-' && value != sensitiveValuePlaceholder)
      .toList(growable: false);
}

List<CatalogFilterOption> buildFilterOptions(
  Iterable<String> values, {
  required String allLabel,
}) {
  final counts = <String, int>{};
  for (final value in values) {
    final normalized = value.trim().isEmpty ? 'unknown' : value.trim();
    counts[normalized] = (counts[normalized] ?? 0) + 1;
  }

  final options = counts.entries.toList()
    ..sort((a, b) => a.key.compareTo(b.key));

  return [
    CatalogFilterOption(
      value: allFilterValue,
      label: allLabel,
      count: counts.values.fold<int>(0, (total, count) => total + count),
    ),
    for (final option in options)
      CatalogFilterOption(
        value: option.key,
        label: option.key,
        count: option.value,
      ),
  ];
}

List<List<String>> rowsFromMaps(
  List<Map<String, Object?>> items,
  List<String> keys,
) {
  return [
    for (final item in items) [for (final key in keys) displayValue(item[key])],
  ];
}
