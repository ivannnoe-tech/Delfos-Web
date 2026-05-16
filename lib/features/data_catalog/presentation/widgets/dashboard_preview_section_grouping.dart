// Section-grouping logic for the dashboard preview demo panel. Split out of
// `dashboard_preview_demo_panel.dart` (via `part`) so that file keeps only
// the UI widgets and stays within the size guideline. This part holds the
// pure transformation that buckets preview widgets into declarative sections.
part of 'dashboard_preview_demo_panel.dart';

class _PreviewSectionGroup {
  const _PreviewSectionGroup({
    required this.id,
    required this.title,
    required this.widgets,
    this.description,
    this.metadata = const {},
  });

  final String id;
  final String title;
  final String? description;
  final Map<String, Object?> metadata;
  final List<DashboardPreviewWidget> widgets;
}

class _SectionSpec {
  const _SectionSpec({
    required this.id,
    required this.title,
    required this.widgetKeys,
    this.description,
    this.metadata = const {},
  });

  final String id;
  final String title;
  final String? description;
  final Map<String, Object?> metadata;
  final Set<String> widgetKeys;
}

int _columnCount(double width) {
  if (width >= 1120) {
    return 3;
  }
  if (width >= 720) {
    return 2;
  }
  return 1;
}

List<_PreviewSectionGroup> _buildSectionGroups({
  required DashboardDefinition? definition,
  required List<DashboardPreviewWidget> widgets,
}) {
  final specs = _sectionSpecs(definition);
  if (specs.isEmpty) {
    return [
      _PreviewSectionGroup(
        id: 'overview',
        title: 'Visão geral',
        widgets: widgets,
      ),
    ];
  }

  final buckets = <String, List<DashboardPreviewWidget>>{
    for (final spec in specs) spec.id: <DashboardPreviewWidget>[],
  };
  final fallbackWidgets = <DashboardPreviewWidget>[];
  final declarations = _widgetDeclarations(definition);

  for (final widget in widgets) {
    final sectionId = _sectionIdForWidget(
      widget: widget,
      specs: specs,
      declaration: declarations[widget.widgetKey],
    );

    if (sectionId == null) {
      fallbackWidgets.add(widget);
    } else {
      buckets[sectionId]!.add(widget);
    }
  }

  return [
    for (final spec in specs)
      _PreviewSectionGroup(
        id: spec.id,
        title: spec.title,
        description: spec.description,
        metadata: spec.metadata,
        widgets: buckets[spec.id] ?? const [],
      ),
    if (fallbackWidgets.isNotEmpty)
      _PreviewSectionGroup(
        id: 'fallback',
        title: 'Widgets sem seção',
        widgets: fallbackWidgets,
      ),
  ];
}

List<_SectionSpec> _sectionSpecs(DashboardDefinition? definition) {
  if (definition == null || definition.sections.isEmpty) {
    return const [];
  }

  return [
    for (var index = 0; index < definition.sections.length; index += 1)
      _sectionSpec(definition.sections[index], index),
  ];
}

_SectionSpec _sectionSpec(Map<String, Object?> section, int index) {
  final rawId = _readFirstString(section, const [
    'id',
    'sectionId',
    'key',
    'sectionKey',
  ]);
  final id = rawId ?? 'section-${index + 1}';
  final title = _readFirstString(section, const [
        'title',
        'name',
        'label',
      ]) ??
      _humanize(id);

  return _SectionSpec(
    id: id,
    title: title,
    description: _readFirstString(section, const ['description', 'summary']),
    metadata: _safeMap(section['metadata']),
    widgetKeys: _sectionWidgetKeys(section),
  );
}

Map<String, Map<String, Object?>> _widgetDeclarations(
  DashboardDefinition? definition,
) {
  if (definition == null || definition.widgets.isEmpty) {
    return const {};
  }

  return {
    for (final widget in definition.widgets)
      if (_declarationWidgetKey(widget) case final key?) key: widget,
  };
}

String? _sectionIdForWidget({
  required DashboardPreviewWidget widget,
  required List<_SectionSpec> specs,
  required Map<String, Object?>? declaration,
}) {
  for (final spec in specs) {
    if (spec.widgetKeys.contains(widget.widgetKey)) {
      return spec.id;
    }
  }

  final sectionRef =
      declaration == null ? null : _declarationSectionRef(declaration);
  if (sectionRef == null) {
    return null;
  }

  for (final spec in specs) {
    if (_matchesSection(spec, sectionRef)) {
      return spec.id;
    }
  }

  return null;
}

bool _matchesSection(_SectionSpec spec, String ref) {
  final normalizedRef = ref.toLowerCase().trim();
  return normalizedRef == spec.id.toLowerCase().trim() ||
      normalizedRef == spec.title.toLowerCase().trim();
}

Set<String> _sectionWidgetKeys(Map<String, Object?> section) {
  final values = <String>{};
  for (final field in const ['widgets', 'widgetKeys', 'widgetIds']) {
    final raw = section[field];
    if (raw is List) {
      for (final item in raw) {
        if (item is String && item.trim().isNotEmpty) {
          values.add(item.trim());
        }
        if (item is Map) {
          final normalized = _safeMap(item);
          final key = _declarationWidgetKey(normalized);
          if (key != null) {
            values.add(key);
          }
        }
      }
    }
  }
  return values;
}

String? _declarationWidgetKey(Map<String, Object?> widget) {
  return _readFirstString(widget, const ['widgetKey', 'key', 'id']);
}

String? _declarationSectionRef(Map<String, Object?> widget) {
  return _readFirstString(widget, const [
        'sectionId',
        'sectionKey',
        'sectionRef',
        'section',
        'sectionName',
      ]) ??
      _readFirstString(_safeMap(widget['layout']), const [
        'sectionId',
        'sectionKey',
        'section',
      ]);
}

String? _readFirstString(Map<String, Object?> values, List<String> keys) {
  for (final key in keys) {
    final value = values[key];
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
    if (value is Map) {
      final nested = _readFirstString(_safeMap(value), const [
        'id',
        'key',
        'sectionId',
        'sectionKey',
        'title',
        'name',
      ]);
      if (nested != null) {
        return nested;
      }
    }
  }
  return null;
}

Map<String, Object?> _safeMap(Object? value) {
  if (value is! Map) {
    return const {};
  }

  return {
    for (final entry in value.entries)
      if (entry.key != null) entry.key.toString(): entry.value,
  };
}

String _dashboardTitle(
  DashboardPreviewResult result,
  DashboardDefinition? definition,
) {
  if (definition != null && definition.name.trim().isNotEmpty) {
    return definition.name.trim();
  }

  final metaTitle = result.meta['dashboardTitle'] ?? result.meta['title'];
  if (metaTitle is String && metaTitle.trim().isNotEmpty) {
    return metaTitle.trim();
  }

  return result.dashboardKey
      .split(RegExp('[_-]+'))
      .where((part) => part.trim().isNotEmpty)
      .map((part) => part[0].toUpperCase() + part.substring(1))
      .join(' ');
}

String _humanize(String value) {
  final parts = value
      .split(RegExp('[_-]+'))
      .where((part) => part.trim().isNotEmpty)
      .toList(growable: false);
  if (parts.isEmpty) {
    return value;
  }

  return parts
      .map((part) => part[0].toUpperCase() + part.substring(1))
      .join(' ');
}

DashboardDefinition? _findDefinition(
  List<DashboardDefinition>? definitions,
  String id,
) {
  if (definitions == null) {
    return null;
  }

  for (final definition in definitions) {
    if (definition.id == id) {
      return definition;
    }
  }
  return null;
}

int? _readMetaInt(Map<String, Object?> meta, String key) {
  final value = meta[key];
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  return null;
}
