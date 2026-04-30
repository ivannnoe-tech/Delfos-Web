import 'preview_table_dto.dart';
import 'preview_value_reader.dart';

class QueryPreviewResultDto {
  const QueryPreviewResultDto({
    required this.mode,
    required this.queryDefinitionId,
    required this.queryKey,
    required this.generatedAt,
    required this.columns,
    required this.rows,
    required this.meta,
  });

  factory QueryPreviewResultDto.fromJson(Map<String, Object?> json) {
    return QueryPreviewResultDto(
      mode: readString(json, 'mode'),
      queryDefinitionId: readString(json, 'queryDefinitionId'),
      queryKey: readString(json, 'queryKey'),
      generatedAt: readString(json, 'generatedAt'),
      columns: readMapList(json, 'columns')
          .map(PreviewColumnDto.fromJson)
          .toList(growable: false),
      rows: readMapList(json, 'rows'),
      meta: readMap(json['meta']),
    );
  }

  final String mode;
  final String queryDefinitionId;
  final String queryKey;
  final String generatedAt;
  final List<PreviewColumnDto> columns;
  final List<Map<String, Object?>> rows;
  final Map<String, Object?> meta;
}
