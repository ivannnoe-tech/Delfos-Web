class ReportDefinitionListResponseDto<T> {
  const ReportDefinitionListResponseDto({required this.items});

  factory ReportDefinitionListResponseDto.fromJson(
    Object? json,
    T Function(Map<String, Object?> json) fromJson,
  ) {
    final map = json is Map ? json.cast<String, Object?>() : const {};
    final items = map['items'];
    if (items is! List) {
      return const ReportDefinitionListResponseDto(items: []);
    }

    return ReportDefinitionListResponseDto(
      items: items
          .whereType<Map>()
          .map((item) => fromJson(item.cast<String, Object?>()))
          .toList(growable: false),
    );
  }

  final List<T> items;
}
