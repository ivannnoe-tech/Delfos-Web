import '../../domain/semantic_model.dart';
import '../dto/semantic_model_dto.dart';

extension SemanticModelDtoMapper on SemanticModelDto {
  SemanticModel toDomain() {
    return SemanticModel(
      id: id,
      tenantId: tenantId,
      modelKey: modelKey,
      name: name,
      description: description,
      status: status,
      datasetKeys: datasetKeys,
      owner: owner,
      steward: steward,
      certificationOwner: certificationOwner,
      tags: tags,
      measures: measures,
      dimensions: dimensions,
      glossaryTerms: glossaryTerms,
      quality: quality,
      metadata: metadata,
      settings: settings,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
