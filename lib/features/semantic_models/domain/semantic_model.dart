/// Declarative semantic model — metadata-only.
///
/// Mirrors the `delfos-api` semantic-models contract. Measures, dimensions and
/// glossary terms are kept as declarative maps; nothing here is executed,
/// resolved or materialized.
class SemanticModel {
  const SemanticModel({
    required this.id,
    required this.tenantId,
    required this.modelKey,
    required this.name,
    required this.status,
    required this.datasetKeys,
    required this.tags,
    required this.measures,
    required this.dimensions,
    required this.glossaryTerms,
    required this.quality,
    required this.metadata,
    required this.settings,
    this.description,
    this.owner,
    this.steward,
    this.certificationOwner,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String tenantId;
  final String modelKey;
  final String name;
  final String? description;
  final String status;
  final List<String> datasetKeys;
  final String? owner;
  final String? steward;
  final String? certificationOwner;
  final List<String> tags;
  final List<Map<String, Object?>> measures;
  final List<Map<String, Object?>> dimensions;
  final List<Map<String, Object?>> glossaryTerms;
  final Map<String, Object?> quality;
  final Map<String, Object?> metadata;
  final Map<String, Object?> settings;
  final String? createdAt;
  final String? updatedAt;

  int get measureCount => measures.length;
  int get dimensionCount => dimensions.length;
  int get glossaryCount => glossaryTerms.length;
}

/// Draft used when creating a semantic model.
class SemanticModelDraft {
  const SemanticModelDraft({
    required this.tenantId,
    required this.modelKey,
    required this.name,
    required this.status,
    required this.datasetKeys,
    required this.tags,
    this.description,
    this.owner,
    this.steward,
    this.certificationOwner,
    this.measures = const [],
    this.dimensions = const [],
    this.glossaryTerms = const [],
    this.quality,
  });

  final String tenantId;
  final String modelKey;
  final String name;
  final String? description;
  final String status;
  final List<String> datasetKeys;
  final String? owner;
  final String? steward;
  final String? certificationOwner;
  final List<String> tags;
  final List<Map<String, Object?>> measures;
  final List<Map<String, Object?>> dimensions;
  final List<Map<String, Object?>> glossaryTerms;
  final Map<String, Object?>? quality;
}

/// Update payload — every field optional.
class SemanticModelUpdate {
  const SemanticModelUpdate({
    this.modelKey,
    this.name,
    this.description,
    this.status,
    this.datasetKeys,
    this.owner,
    this.steward,
    this.certificationOwner,
    this.tags,
    this.measures,
    this.dimensions,
    this.glossaryTerms,
    this.quality,
  });

  final String? modelKey;
  final String? name;
  final String? description;
  final String? status;
  final List<String>? datasetKeys;
  final String? owner;
  final String? steward;
  final String? certificationOwner;
  final List<String>? tags;
  final List<Map<String, Object?>>? measures;
  final List<Map<String, Object?>>? dimensions;
  final List<Map<String, Object?>>? glossaryTerms;
  final Map<String, Object?>? quality;
}
