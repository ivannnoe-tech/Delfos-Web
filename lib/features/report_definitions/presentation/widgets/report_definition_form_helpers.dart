part of 'report_definition_form_dialog.dart';

String _pickValue(List<String> values, String? candidate, String fallback) {
  final normalized = candidate?.trim();
  if (normalized != null && values.contains(normalized)) {
    return normalized;
  }
  return fallback;
}

String? _pickNullableValue(List<String> values, String? candidate) {
  final normalized = candidate?.trim();
  if (normalized != null && values.contains(normalized)) {
    return normalized;
  }
  return null;
}

String? _validReference(String? candidate, Iterable<String> validValues) {
  final normalized = candidate?.trim();
  if (normalized == null || normalized.isEmpty) {
    return null;
  }
  return validValues.contains(normalized) ? normalized : null;
}

String? _readOptionalString(Map<String, Object?> value, String key) {
  final item = value[key];
  if (item is String && item.trim().isNotEmpty) {
    return item.trim();
  }
  return null;
}

int? _readOptionalInt(Map<String, Object?> value, String key) {
  final item = value[key];
  if (item is int) {
    return item;
  }
  if (item is num) {
    return item.toInt();
  }
  return null;
}
