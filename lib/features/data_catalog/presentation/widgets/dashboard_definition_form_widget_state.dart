import 'package:flutter/material.dart';

import '../../../../core/security/sensitive_values.dart';
import 'dashboard_definition_form_models.dart';

class DashboardWidgetFormState {
  DashboardWidgetFormState({
    required this.id,
    required this.keyController,
    required this.titleController,
    required this.descriptionController,
    required this.orderController,
    required this.colsController,
    required this.rowsController,
    required this.xController,
    required this.yController,
    required this.xFieldController,
    required this.yFieldsController,
    required this.groupByController,
    required this.formatController,
    required this.optionsController,
    required this.preset,
    required this.type,
    required this.sectionKey,
    required this.queryDefinitionId,
    required this.chartType,
    this.clickMode = 'none',
    this.clickTarget,
  });

  factory DashboardWidgetFormState.empty(int index) {
    return DashboardWidgetFormState(
      id: 'new-$index',
      keyController: TextEditingController(text: 'widget_$index'),
      titleController: TextEditingController(text: 'Widget $index'),
      descriptionController: TextEditingController(),
      orderController: TextEditingController(text: '$index'),
      colsController: TextEditingController(text: '3'),
      rowsController: TextEditingController(text: '1'),
      xController: TextEditingController(),
      yController: TextEditingController(),
      xFieldController: TextEditingController(),
      yFieldsController: TextEditingController(),
      groupByController: TextEditingController(),
      formatController: TextEditingController(),
      optionsController: TextEditingController(text: '{}'),
      preset: 'kpi',
      type: dashboardDefinitionWidgetTypes.first,
      sectionKey: null,
      queryDefinitionId: null,
      chartType: 'number',
    );
  }

  factory DashboardWidgetFormState.fromMap(Map<String, Object?> value) {
    final size = _readMap(value, 'size');
    final position = _readMap(value, 'position');
    final visualization = _readMap(value, 'visualization');
    final options = _readMap(value, 'options');
    final type = pickDashboardDefinitionValue(
      dashboardDefinitionWidgetTypes,
      _readOptionalString(value, 'type'),
      dashboardDefinitionWidgetTypes.first,
    );
    final chartType = pickNullableDashboardDefinitionValue(
      dashboardDefinitionChartTypes,
      _readOptionalString(visualization, 'chartType'),
    );
    final clickBehavior = _readMap(value, 'clickBehavior');
    return DashboardWidgetFormState(
      id: _readString(value, const ['key', 'widgetKey', 'id']),
      keyController: TextEditingController(
        text: _readString(value, const ['key', 'widgetKey', 'id']),
      ),
      titleController: TextEditingController(
        text: _readString(value, const ['title', 'label', 'name']),
      ),
      descriptionController: TextEditingController(
        text: _readString(value, const ['description']),
      ),
      orderController: TextEditingController(
        text: (_readOptionalInt(value, 'order') ?? 0).toString(),
      ),
      colsController: TextEditingController(
        text: _readOptionalInt(size, 'cols')?.toString(),
      ),
      rowsController: TextEditingController(
        text: _readOptionalInt(size, 'rows')?.toString(),
      ),
      xController: TextEditingController(
        text: _readOptionalInt(position, 'x')?.toString(),
      ),
      yController: TextEditingController(
        text: _readOptionalInt(position, 'y')?.toString(),
      ),
      xFieldController: TextEditingController(
        text: _readString(visualization, const ['xField']),
      ),
      yFieldsController: TextEditingController(
        text: _readStringList(visualization, 'yFields').join(', '),
      ),
      groupByController: TextEditingController(
        text: _readString(visualization, const ['groupBy']),
      ),
      formatController: TextEditingController(
        text: _readString(visualization, const ['format']),
      ),
      optionsController: TextEditingController(
        text: prettyDashboardDefinitionJson(
          safeDashboardDefinitionJsonMap(options),
        ),
      ),
      preset: _inferPreset(type: type, chartType: chartType, options: options),
      type: type,
      sectionKey: _readOptionalString(value, 'sectionKey'),
      queryDefinitionId: _readOptionalString(value, 'queryDefinitionId'),
      chartType: chartType,
      clickMode: _readOptionalString(clickBehavior, 'mode') ?? 'none',
      clickTarget: _readOptionalString(clickBehavior, 'target'),
    );
  }

  final String id;
  final TextEditingController keyController;
  final TextEditingController titleController;
  final TextEditingController descriptionController;
  final TextEditingController orderController;
  final TextEditingController colsController;
  final TextEditingController rowsController;
  final TextEditingController xController;
  final TextEditingController yController;
  final TextEditingController xFieldController;
  final TextEditingController yFieldsController;
  final TextEditingController groupByController;
  final TextEditingController formatController;
  final TextEditingController optionsController;
  String preset;
  String type;
  String? sectionKey;
  String? queryDefinitionId;
  String? chartType;
  String clickMode;
  String? clickTarget;

  Map<String, Object?> toPayload() {
    final size = <String, Object?>{
      if (colsController.text.trim().isNotEmpty)
        'cols': int.parse(colsController.text.trim()),
      if (rowsController.text.trim().isNotEmpty)
        'rows': int.parse(rowsController.text.trim()),
    };
    final position = <String, Object?>{
      if (xController.text.trim().isNotEmpty)
        'x': int.parse(xController.text.trim()),
      if (yController.text.trim().isNotEmpty)
        'y': int.parse(yController.text.trim()),
    };
    final safeYFields = dashboardDefinitionCsvValues(yFieldsController.text)
        .map(sanitizeDeclarativeText)
        .where((value) => value != '-' && value != sensitiveValuePlaceholder)
        .toList(growable: false);
    final visualization = sanitizeDeclarativeMetadata({
      if (chartType != null) 'chartType': chartType,
      if (xFieldController.text.trim().isNotEmpty)
        'xField': xFieldController.text.trim(),
      if (safeYFields.isNotEmpty) 'yFields': safeYFields,
      if (groupByController.text.trim().isNotEmpty)
        'groupBy': groupByController.text.trim(),
      if (formatController.text.trim().isNotEmpty)
        'format': formatController.text.trim(),
    });

    return {
      'key': keyController.text.trim(),
      'title': titleController.text.trim(),
      if (descriptionController.text.trim().isNotEmpty)
        'description': descriptionController.text.trim(),
      'type': type,
      if (queryDefinitionId != null) 'queryDefinitionId': queryDefinitionId,
      if (sectionKey != null) 'sectionKey': sectionKey,
      'order': int.parse(orderController.text.trim()),
      if (size.isNotEmpty) 'size': size,
      if (position.isNotEmpty) 'position': position,
      if (visualization.isNotEmpty) 'visualization': visualization,
      'options': parseDashboardDefinitionJsonObject(optionsController.text),
      if (clickMode != 'none')
        'clickBehavior': {
          'mode': clickMode,
          if (clickTarget != null && clickTarget!.trim().isNotEmpty)
            'target': clickTarget!.trim(),
        },
    };
  }

  void applyPreset(String value) {
    preset = value;
    type = dashboardDefinitionWidgetTypeForPreset(value);
    switch (value) {
      case 'kpi':
        _removeFoundationPreset();
        chartType = 'number';
        if (colsController.text.trim().isEmpty) {
          colsController.text = '3';
        }
        if (rowsController.text.trim().isEmpty) {
          rowsController.text = '1';
        }
      case 'chart':
        _removeFoundationPreset();
        chartType = chartType == 'number' || chartType == 'table'
            ? 'bar'
            : chartType ?? 'bar';
        if (colsController.text.trim().isEmpty) {
          colsController.text = '6';
        }
        if (rowsController.text.trim().isEmpty) {
          rowsController.text = '3';
        }
      case 'table':
        _removeFoundationPreset();
        chartType = 'table';
        if (colsController.text.trim().isEmpty) {
          colsController.text = '6';
        }
        if (rowsController.text.trim().isEmpty) {
          rowsController.text = '3';
        }
      case 'ranking':
        chartType = 'bar';
        if (colsController.text.trim().isEmpty) {
          colsController.text = '4';
        }
        if (rowsController.text.trim().isEmpty) {
          rowsController.text = '3';
        }
        _mergeSafeOptions({'foundationPreset': 'ranking'});
      case 'text_info':
        _removeFoundationPreset();
        chartType = null;
        if (colsController.text.trim().isEmpty) {
          colsController.text = '4';
        }
        if (rowsController.text.trim().isEmpty) {
          rowsController.text = '2';
        }
      default:
        _removeFoundationPreset();
        chartType = null;
    }
  }

  void _mergeSafeOptions(Map<String, Object?> values) {
    final current = parseDashboardDefinitionJsonObject(optionsController.text);
    optionsController.text = prettyDashboardDefinitionJson({
      ...current,
      ...sanitizeDeclarativeMetadata(values),
    });
  }

  void _removeFoundationPreset() {
    final current = parseDashboardDefinitionJsonObject(optionsController.text)
      ..remove('foundationPreset');
    optionsController.text = prettyDashboardDefinitionJson(current);
  }

  void dispose() {
    keyController.dispose();
    titleController.dispose();
    descriptionController.dispose();
    orderController.dispose();
    colsController.dispose();
    rowsController.dispose();
    xController.dispose();
    yController.dispose();
    xFieldController.dispose();
    yFieldsController.dispose();
    groupByController.dispose();
    formatController.dispose();
    optionsController.dispose();
  }
}

String _inferPreset({
  required String type,
  required String? chartType,
  required Map<String, Object?> options,
}) {
  final preset = options['foundationPreset'];
  if (preset == 'ranking') {
    return 'ranking';
  }
  return switch (type) {
    'metric_card' => 'kpi',
    'table' => 'table',
    'text' => 'text_info',
    'chart' => chartType == 'table' ? 'table' : 'chart',
    _ => 'chart',
  };
}

String pickDashboardDefinitionValue(
  List<String> values,
  String? value,
  String fallback,
) {
  return values.contains(value) ? value! : fallback;
}

String? pickNullableDashboardDefinitionValue(
  List<String> values,
  String? value,
) {
  return values.contains(value) ? value : null;
}

String _readString(Map<String, Object?> value, List<String> keys) {
  for (final key in keys) {
    final item = value[key];
    if (item is String && item.trim().isNotEmpty) {
      return item.trim();
    }
  }
  return '';
}

String? _readOptionalString(Map<String, Object?> value, String key) {
  final item = value[key];
  if (item is String && item.trim().isNotEmpty) {
    return item.trim();
  }
  return null;
}

int? _readOptionalInt(Map<String, Object?> value, String key) {
  final item = value[key];
  if (item is int) {
    return item;
  }
  if (item is num) {
    return item.toInt();
  }
  return null;
}

Map<String, Object?> _readMap(Map<String, Object?> value, String key) {
  final item = value[key];
  if (item is! Map) {
    return const {};
  }
  return {
    for (final entry in item.entries) entry.key.toString(): entry.value,
  };
}

List<String> _readStringList(Map<String, Object?> value, String key) {
  final item = value[key];
  if (item is! List) {
    return const [];
  }
  return item.whereType<String>().toList(growable: false);
}
