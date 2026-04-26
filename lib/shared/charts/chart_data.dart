class ChartDataPoint {
  const ChartDataPoint({
    required this.category,
    required this.value,
    this.label,
    this.metadata = const {},
  });

  final String category;
  final num value;
  final String? label;
  final Map<String, Object?> metadata;
}

class ChartSeries {
  const ChartSeries({
    required this.name,
    required this.points,
    this.unit,
  });

  final String name;
  final List<ChartDataPoint> points;
  final String? unit;
}

class ChartData {
  const ChartData({
    required this.series,
    this.categories = const [],
    this.fallbackRows = const [],
  });

  final List<ChartSeries> series;
  final List<String> categories;
  final List<Map<String, Object?>> fallbackRows;

  bool get isEmpty => series.every((item) => item.points.isEmpty);
}
