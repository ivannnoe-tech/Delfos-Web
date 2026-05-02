const sensitiveValuePlaceholder = '[valor omitido]';

bool looksSensitiveValue(String value) {
  final normalized = value.toLowerCase();
  return normalized.contains('secret') ||
      normalized.contains('token') ||
      normalized.contains('password') ||
      normalized.contains('passwd') ||
      normalized.contains('api_key') ||
      normalized.contains('apikey') ||
      normalized.contains('clientsecret') ||
      normalized.contains('client_secret') ||
      normalized.contains('private_key') ||
      normalized.contains('authorization') ||
      normalized.contains('credential') ||
      normalized.contains('connectionstring') ||
      normalized.contains('connection_string');
}

String sanitizeDeclarativeText(String value) {
  final normalized = value.trim();
  if (normalized.isEmpty) {
    return '-';
  }
  if (looksSensitiveValue(normalized)) {
    return sensitiveValuePlaceholder;
  }
  return normalized;
}

Object? sanitizeDeclarativeValue(Object? value) {
  if (value == null) {
    return null;
  }

  if (value is String) {
    return sanitizeDeclarativeText(value);
  }

  if (value is num || value is bool) {
    return value;
  }

  if (value is Iterable) {
    return value
        .map(sanitizeDeclarativeValue)
        .where((item) => item != null && item != sensitiveValuePlaceholder)
        .toList(growable: false);
  }

  if (value is Map) {
    return sanitizeDeclarativeMetadata({
      for (final entry in value.entries) entry.key.toString(): entry.value,
    });
  }

  return sanitizeDeclarativeText(value.toString());
}

Map<String, Object?> sanitizeDeclarativeMetadata(Map<String, Object?> values) {
  final sanitized = <String, Object?>{};
  for (final entry in values.entries) {
    final key = entry.key.trim();
    if (key.isEmpty || looksSensitiveValue(key)) {
      continue;
    }

    final value = sanitizeDeclarativeValue(entry.value);
    if (value == null || value == sensitiveValuePlaceholder) {
      continue;
    }

    if (value is Iterable && value.isEmpty) {
      continue;
    }
    if (value is Map && value.isEmpty) {
      continue;
    }

    sanitized[key] = value;
  }
  return sanitized;
}
