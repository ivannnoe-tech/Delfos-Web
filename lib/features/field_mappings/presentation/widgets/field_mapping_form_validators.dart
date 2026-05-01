import '../../domain/field_mapping.dart';

String? requiredMappingText(String? value) {
  final normalized = value?.trim() ?? '';
  if (normalized.isEmpty) {
    return 'Campo obrigatorio.';
  }
  if (looksSensitiveMappingValue(normalized)) {
    return 'Valor com aparencia sensivel nao permitido.';
  }
  return null;
}

String? validDatasetKey(String? value) {
  final requiredError = requiredMappingText(value);
  if (requiredError != null) {
    return requiredError;
  }
  final normalized = value!.trim();
  if (!RegExp(r'^[a-z0-9]+(?:[-_][a-z0-9]+)*$').hasMatch(normalized)) {
    return 'Use letras minusculas, numeros, hifen ou underscore.';
  }
  if (normalized.length > 80) {
    return 'Limite maximo de 80 caracteres.';
  }
  return null;
}

String? validSourcePath(String? value) {
  final requiredError = requiredMappingText(value);
  if (requiredError != null) {
    return requiredError;
  }
  if (value!.trim().length > 160) {
    return 'Limite maximo de 160 caracteres.';
  }
  return null;
}

String? validTargetField(String? value) {
  final requiredError = requiredMappingText(value);
  if (requiredError != null) {
    return requiredError;
  }
  if (value!.trim().length > 120) {
    return 'Limite maximo de 120 caracteres.';
  }
  return null;
}

String? safeOptionalMongoId(String? value) {
  final normalized = value?.trim() ?? '';
  if (normalized.isEmpty) {
    return null;
  }
  if (looksSensitiveMappingValue(normalized)) {
    return 'Valor com aparencia sensivel nao permitido.';
  }
  if (!RegExp(r'^[0-9a-fA-F]{24}$').hasMatch(normalized)) {
    return 'Informe um ObjectId valido ou deixe em branco.';
  }
  return null;
}
