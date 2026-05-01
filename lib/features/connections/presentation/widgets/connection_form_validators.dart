String? requiredSafeText(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Campo obrigatorio.';
  }
  if (containsSensitiveMarker(value)) {
    return 'Use apenas metadados seguros.';
  }
  return null;
}

String? validConnectionUrl(String? value) {
  final requiredError = requiredSafeText(value);
  if (requiredError != null) {
    return requiredError;
  }

  final uri = Uri.tryParse(value!.trim());
  if (uri == null ||
      !uri.hasScheme ||
      uri.host.isEmpty ||
      !['http', 'https'].contains(uri.scheme)) {
    return 'Informe uma URL http ou https com protocolo.';
  }
  if (uri.hasQuery || uri.hasFragment || uri.userInfo.isNotEmpty) {
    return 'Use apenas a URL base, sem query, fragmento ou usuario.';
  }

  return null;
}

String? safeOptionalText(String? value) {
  if (value == null || value.trim().isEmpty) {
    return null;
  }
  if (containsSensitiveMarker(value)) {
    return 'Use apenas metadados seguros.';
  }
  return null;
}

String? safeOptionalReference(String? value) {
  if (value == null || value.trim().isEmpty) {
    return null;
  }
  if (containsSensitiveMarker(value) ||
      value.contains('://') ||
      value.contains('=')) {
    return 'Informe apenas uma referencia tecnica, nao credencial real.';
  }
  return null;
}

String? validHeaderList(String? value) {
  if (value == null || value.trim().isEmpty) {
    return null;
  }

  final headers = value.split(',').map((item) => item.trim());
  final invalid = headers.where((item) {
    return item.isNotEmpty && !RegExp(r'^[a-zA-Z0-9-]+$').hasMatch(item);
  });
  if (invalid.isNotEmpty) {
    return 'Use apenas nomes de header com letras, numeros e hifen.';
  }
  return null;
}

bool containsSensitiveMarker(String value) {
  final normalized = value.toLowerCase();
  return normalized.contains('secret') ||
      normalized.contains('token') ||
      normalized.contains('password') ||
      normalized.contains('api_key') ||
      normalized.contains('apikey') ||
      normalized.contains('private_key');
}
