import '../../domain/field_mapping.dart';
import '../dto/field_mapping_dto.dart';

extension FieldMappingDtoMapper on FieldMappingDto {
  FieldMapping toDomain() {
    return FieldMapping(
      id: id,
      tenantId: tenantId,
      connectionId: _safeOptional(connectionId),
      datasetKey: _safeRequired(datasetKey),
      sourcePath: sourcePath,
      targetField: targetField,
      targetType: _safeRequired(targetType),
      required: required,
      transform: _safeOptional(transform),
      status: _safeRequired(status),
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

String _safeRequired(String value) {
  final normalized = value.trim();
  if (normalized.isEmpty || looksSensitiveMappingValue(normalized)) {
    return 'unknown';
  }
  return normalized;
}

String? _safeOptional(String? value) {
  final normalized = value?.trim();
  if (normalized == null || normalized.isEmpty) {
    return null;
  }
  if (looksSensitiveMappingValue(normalized)) {
    return null;
  }
  return normalized;
}
