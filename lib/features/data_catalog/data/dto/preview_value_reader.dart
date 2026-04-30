Map<String, Object?> readMap(Object? value) => normalizeMap(value);

List<Map<String, Object?>> readMapList(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! List) {
    return const [];
  }

  return value
      .map(normalizeMap)
      .where((item) => item.isNotEmpty)
      .toList(growable: false);
}

String readString(
  Map<String, Object?> json,
  String key, {
  String fallback = '',
}) {
  final value = json[key];
  if (value is String && value.trim().isNotEmpty) {
    return value;
  }
  return fallback;
}

String? readOptionalString(Map<String, Object?> json, String key) {
  final value = readString(json, key);
  return value.isEmpty ? null : value;
}

Map<String, Object?> normalizeMap(Object? value) {
  if (value is! Map) {
    return const {};
  }

  return {
    for (final entry in value.entries)
      entry.key.toString(): normalizeValue(entry.value),
  };
}

Object? normalizeValue(Object? value) {
  if (value is Map) {
    return normalizeMap(value);
  }
  if (value is List) {
    return value.map(normalizeValue).toList(growable: false);
  }
  return value;
}
