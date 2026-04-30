import 'preview_table.dart';

class QueryPreviewResult {
  const QueryPreviewResult({
    required this.mode,
    required this.queryDefinitionId,
    required this.queryKey,
    required this.generatedAt,
    required this.columns,
    required this.rows,
    required this.meta,
  });

  final String mode;
  final String queryDefinitionId;
  final String queryKey;
  final String generatedAt;
  final List<PreviewColumn> columns;
  final List<Map<String, Object?>> rows;
  final Map<String, Object?> meta;
}
