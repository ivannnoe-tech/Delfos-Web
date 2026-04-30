import 'preview_value_reader.dart';

class PreviewColumnDto {
  const PreviewColumnDto({
    required this.key,
    required this.label,
    required this.type,
  });

  factory PreviewColumnDto.fromJson(Map<String, Object?> json) {
    return PreviewColumnDto(
      key: readString(json, 'key'),
      label: readString(json, 'label'),
      type: readString(json, 'type', fallback: 'unknown'),
    );
  }

  final String key;
  final String label;
  final String type;
}

class PreviewTableDto {
  const PreviewTableDto({
    required this.columns,
    required this.rows,
  });

  factory PreviewTableDto.fromJson(Map<String, Object?> json) {
    return PreviewTableDto(
      columns: readMapList(json, 'columns')
          .map(PreviewColumnDto.fromJson)
          .toList(growable: false),
      rows: readMapList(json, 'rows'),
    );
  }

  final List<PreviewColumnDto> columns;
  final List<Map<String, Object?>> rows;
}
