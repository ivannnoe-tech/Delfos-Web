import '../../domain/credential.dart';

String? requiredSafeCredentialText(String? value) {
  final normalized = value?.trim() ?? '';
  if (normalized.isEmpty) {
    return 'Campo obrigatorio.';
  }
  if (isSensitiveCredentialKey(normalized)) {
    return 'Use uma descricao segura, sem valor sensivel.';
  }
  return null;
}

String? safeCredentialOptionalText(String? value) {
  final normalized = value?.trim() ?? '';
  if (normalized.isEmpty) {
    return null;
  }
  if (isSensitiveCredentialKey(normalized)) {
    return 'Valor com aparencia sensivel nao permitido.';
  }
  return null;
}

String? safeOptionalMongoId(String? value) {
  final normalized = value?.trim() ?? '';
  if (normalized.isEmpty) {
    return null;
  }
  if (!RegExp(r'^[0-9a-fA-F]{24}$').hasMatch(normalized)) {
    return 'Informe um ObjectId valido ou deixe em branco.';
  }
  return null;
}

String? requiredSecretValue(String? value) {
  final normalized = value ?? '';
  if (normalized.trim().isEmpty) {
    return 'Informe o segredo apenas para envio.';
  }
  if (normalized.length > 8192) {
    return 'Limite maximo de 8192 caracteres.';
  }
  return null;
}
