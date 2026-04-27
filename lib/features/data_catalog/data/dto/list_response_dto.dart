class ListResponseDto<T> {
  const ListResponseDto({required this.items});

  factory ListResponseDto.fromJson(
    Object? data,
    T Function(Map<String, Object?> json) fromJson,
  ) {
    final items = _extractItems(data)
        .map(_normalizeMap)
        .where((item) => item.isNotEmpty)
        .map(fromJson)
        .toList(growable: false);

    return ListResponseDto(items: items);
  }

  final List<T> items;
}

List<Object?> _extractItems(Object? data) {
  if (data is Map) {
    final items = data['items'];
    if (items is List) {
      return items;
    }
  }

  if (data is List) {
    return data;
  }

  return const [];
}

Map<String, Object?> _normalizeMap(Object? value) {
  if (value is! Map) {
    return const {};
  }

  return {
    for (final entry in value.entries) entry.key.toString(): entry.value,
  };
}
