/// Pure declarative validation helpers for nested semantic items. No engine,
/// no query — these only check shape and surface human-readable warnings.
library;

final RegExp _stableKeyPattern = RegExp(r'^[a-z0-9]+(?:[-_][a-z0-9]+)*$');

/// Returns an error message when [value] is not a valid stable key, else null.
String? stableKeyError(String value) {
  if (value.isEmpty) {
    return 'Informe a key.';
  }
  if (!_stableKeyPattern.hasMatch(value)) {
    return 'Use apenas minúsculas, números, "-" ou "_".';
  }
  return null;
}

/// Keys that appear more than once in [keys].
Set<String> duplicateKeys(Iterable<String> keys) {
  final seen = <String>{};
  final dups = <String>{};
  for (final key in keys) {
    if (!seen.add(key)) {
      dups.add(key);
    }
  }
  return dups;
}

/// Declarative warnings for a measure. Never computes anything.
List<String> measureWarnings({
  required String key,
  required String name,
  required String aggregation,
  required String semanticType,
  required String datasetKey,
}) {
  return [
    if (key.isEmpty) 'Key obrigatória.',
    if (name.isEmpty) 'Nome obrigatório.',
    if (aggregation.isEmpty) 'Agregação obrigatória.',
    if (semanticType == 'unknown')
      'Semantic type "unknown" — refine se possível.',
    if (datasetKey.isEmpty) 'Dataset não associado.',
  ];
}

/// Declarative warnings for a dimension.
List<String> dimensionWarnings({
  required String key,
  required String name,
  required String semanticType,
  required String domain,
  required String cardinalityHint,
}) {
  return [
    if (key.isEmpty) 'Key obrigatória.',
    if (name.isEmpty) 'Nome obrigatório.',
    if (domain.isEmpty) 'Domínio obrigatório.',
    if (semanticType == 'unknown')
      'Semantic type "unknown" — refine se possível.',
    if (cardinalityHint == 'unknown')
      'Cardinalidade "unknown" — hint declarativo, não cálculo real.',
  ];
}

/// Declarative warnings for a glossary term. [knownMeasureKeys] /
/// [knownDimensionKeys] are the keys currently declared in the model.
List<String> glossaryTermWarnings({
  required String key,
  required String name,
  required String description,
  required List<String> aliases,
  required List<String> relatedMeasureKeys,
  required List<String> relatedDimensionKeys,
  required Set<String> knownMeasureKeys,
  required Set<String> knownDimensionKeys,
}) {
  final aliasDups = duplicateKeys(aliases);
  final danglingMeasures =
      relatedMeasureKeys.where((k) => !knownMeasureKeys.contains(k));
  final danglingDimensions =
      relatedDimensionKeys.where((k) => !knownDimensionKeys.contains(k));
  return [
    if (key.isEmpty) 'Key obrigatória.',
    if (name.isEmpty) 'Nome obrigatório.',
    if (description.isEmpty) 'Descrição ausente.',
    if (aliasDups.isNotEmpty) 'Alias duplicado: ${aliasDups.join(", ")}.',
    for (final k in danglingMeasures) 'Measure relacionada inexistente: $k.',
    for (final k in danglingDimensions)
      'Dimension relacionada inexistente: $k.',
  ];
}
