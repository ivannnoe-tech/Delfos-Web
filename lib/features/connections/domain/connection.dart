class Connection {
  const Connection({
    required this.id,
    required this.tenantId,
    required this.name,
    required this.type,
    required this.baseUrl,
    required this.authType,
    required this.hasCredentialReference,
    required this.allowedHeaders,
    required this.metadata,
    required this.status,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String tenantId;
  final String name;
  final String type;
  final String baseUrl;
  final String authType;
  final bool hasCredentialReference;
  final List<String> allowedHeaders;
  final Map<String, Object?> metadata;
  final String status;
  final String? createdAt;
  final String? updatedAt;

  String get shortId {
    if (id.length <= 10) {
      return id;
    }

    return '${id.substring(0, 6)}...${id.substring(id.length - 4)}';
  }

  String get provider {
    return _metadataString('provider') ??
        _metadataString('system') ??
        _metadataString('sourceSystem') ??
        type;
  }

  String get sourceType {
    return _metadataString('sourceType') ?? type;
  }

  String? get description => _metadataString('description');

  String? get environment => _metadataString('environment');

  String get safeBaseUrl => sanitizeConnectionUrl(baseUrl);

  String? _metadataString(String key) {
    final value = metadata[key];
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }

    return null;
  }
}

class ConnectionDraft {
  const ConnectionDraft({
    required this.tenantId,
    required this.name,
    required this.type,
    required this.baseUrl,
    required this.authType,
    required this.status,
    required this.allowedHeaders,
    required this.metadata,
    this.credentialRef,
  });

  final String tenantId;
  final String name;
  final String type;
  final String baseUrl;
  final String authType;
  final String? credentialRef;
  final List<String> allowedHeaders;
  final Map<String, Object?> metadata;
  final String status;
}

class ConnectionSafeUpdate {
  const ConnectionSafeUpdate({
    this.name,
    this.allowedHeaders,
    this.metadata,
    this.status,
  });

  final String? name;
  final List<String>? allowedHeaders;
  final Map<String, Object?>? metadata;
  final String? status;
}

String sanitizeConnectionUrl(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) {
    return '-';
  }

  final uri = Uri.tryParse(trimmed);
  if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
    return _maskSensitiveFragments(trimmed);
  }

  final buffer = StringBuffer('${uri.scheme}://${uri.host}');
  if (uri.hasPort) {
    buffer.write(':${uri.port}');
  }
  buffer.write(uri.path);

  return buffer.toString();
}

Map<String, Object?> sanitizeConnectionMetadata(Map<String, Object?> values) {
  final sanitized = <String, Object?>{};
  for (final entry in values.entries) {
    final key = entry.key.trim();
    if (key.isEmpty || _looksSensitive(key)) {
      continue;
    }

    final value = entry.value;
    if (value is String) {
      final normalized = value.trim();
      if (normalized.isNotEmpty && !_looksSensitive(normalized)) {
        sanitized[key] = normalized;
      }
      continue;
    }

    if (value is num || value is bool) {
      sanitized[key] = value;
    }
  }

  return sanitized;
}

String _maskSensitiveFragments(String value) {
  if (_looksSensitive(value)) {
    return '[valor omitido]';
  }

  return value;
}

bool _looksSensitive(String value) {
  final normalized = value.toLowerCase();
  return normalized.contains('secret') ||
      normalized.contains('token') ||
      normalized.contains('password') ||
      normalized.contains('passwd') ||
      normalized.contains('api_key') ||
      normalized.contains('apikey') ||
      normalized.contains('private_key') ||
      normalized.contains('connectionstring') ||
      normalized.contains('connection_string');
}
