import 'package:flutter/material.dart';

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
    required this.type,
    required this.sectionKey,
    required this.queryDefinitionId,
    required this.chartType,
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
          safeDashboardDefinitionJsonMap(_readMap(value, 'options')),
        ),
      ),
      type: pickDashboardDefinitionValue(
        dashboardDefinitionWidgetTypes,
        _readOptionalString(value, 'type'),
        dashboardDefinitionWidgetTypes.first,
      ),
      sectionKey: _readOptionalString(value, 'sectionKey'),
      queryDefinitionId: _readOptionalString(value, 'queryDefinitionId'),
      chartType: pickNullableDashboardDefinitionValue(
        dashboardDefinitionChartTypes,
        _readOptionalString(visualization, 'chartType'),
      ),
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
  String type;
  String? sectionKey;
  String? queryDefinitionId;
  String? chartType;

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
    final visualization = <String, Object?>{
      if (chartType != null) 'chartType': chartType,
      if (xFieldController.text.trim().isNotEmpty)
        'xField': xFieldController.text.trim(),
      if (dashboardDefinitionCsvValues(yFieldsController.text).isNotEmpty)
        'yFields': dashboardDefinitionCsvValues(yFieldsController.text),
      if (groupByController.text.trim().isNotEmpty)
        'groupBy': groupByController.text.trim(),
      if (formatController.text.trim().isNotEmpty)
        'format': formatController.text.trim(),
    };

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
    };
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
