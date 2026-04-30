class PreviewColumn {
  const PreviewColumn({
    required this.key,
    required this.label,
    required this.type,
  });

  final String key;
  final String label;
  final String type;
}

class PreviewTableData {
  const PreviewTableData({
    required this.columns,
    required this.rows,
  });

  final List<PreviewColumn> columns;
  final List<Map<String, Object?>> rows;
}
