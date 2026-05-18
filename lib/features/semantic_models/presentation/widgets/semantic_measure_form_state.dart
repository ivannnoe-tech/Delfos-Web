import 'package:flutter/widgets.dart';

import 'semantic_model_enums.dart';

/// Mutable editor state for a single declarative measure. Owns its own text
/// controllers; the parent drawer creates, holds and disposes instances.
class MeasureFormState {
  MeasureFormState._({
    required this.keyController,
    required this.nameController,
    required this.descriptionController,
    required this.datasetKeyController,
    required this.fieldKeyController,
    required this.unitController,
    required this.formatHintController,
    required this.ownerController,
    required this.aggregation,
    required this.semanticType,
    required this.status,
    required this.tags,
    required this.isReusable,
  });

  factory MeasureFormState.empty() {
    return MeasureFormState._(
      keyController: TextEditingController(),
      nameController: TextEditingController(),
      descriptionController: TextEditingController(),
      datasetKeyController: TextEditingController(),
      fieldKeyController: TextEditingController(),
      unitController: TextEditingController(),
      formatHintController: TextEditingController(),
      ownerController: TextEditingController(),
      aggregation: semanticMeasureAggregations.first,
      semanticType: 'unknown',
      status: semanticModelStatuses.first,
      tags: <String>[],
      isReusable: false,
    );
  }

  factory MeasureFormState.fromMap(Map<String, Object?> map) {
    String text(String k) => (map[k] as String?)?.trim() ?? '';
    List<String> list(String k) =>
        (map[k] as List?)?.whereType<String>().toList() ?? <String>[];
    String oneOf(String k, List<String> allowed, String fallback) {
      final v = text(k);
      return allowed.contains(v) ? v : fallback;
    }

    final state = MeasureFormState.empty();
    state.keyController.text = text('key');
    state.nameController.text = text('name');
    state.descriptionController.text = text('description');
    state.datasetKeyController.text = text('datasetKey');
    state.fieldKeyController.text = text('fieldKey');
    state.unitController.text = text('unit');
    state.formatHintController.text = text('formatHint');
    state.ownerController.text = text('owner');
    state.aggregation = oneOf(
      'aggregation',
      semanticMeasureAggregations,
      semanticMeasureAggregations.first,
    );
    state.semanticType = oneOf('semanticType', semanticTypes, 'unknown');
    state.status =
        oneOf('status', semanticModelStatuses, semanticModelStatuses.first);
    state.tags
      ..clear()
      ..addAll(list('tags'));
    state.isReusable = map['isReusable'] == true;
    return state;
  }

  final TextEditingController keyController;
  final TextEditingController nameController;
  final TextEditingController descriptionController;
  final TextEditingController datasetKeyController;
  final TextEditingController fieldKeyController;
  final TextEditingController unitController;
  final TextEditingController formatHintController;
  final TextEditingController ownerController;
  String aggregation;
  String semanticType;
  String status;
  final List<String> tags;
  bool isReusable;

  /// Builds the API payload. Blank optional fields are omitted so the
  /// declarative request stays minimal.
  Map<String, Object?> toPayload() {
    String t(TextEditingController c) => c.text.trim();
    final payload = <String, Object?>{
      'key': t(keyController),
      'name': t(nameController),
      'aggregation': aggregation,
      'semanticType': semanticType,
      'status': status,
      'isReusable': isReusable,
    };
    if (t(descriptionController).isNotEmpty) {
      payload['description'] = t(descriptionController);
    }
    if (t(datasetKeyController).isNotEmpty) {
      payload['datasetKey'] = t(datasetKeyController);
    }
    if (t(fieldKeyController).isNotEmpty) {
      payload['fieldKey'] = t(fieldKeyController);
    }
    if (t(unitController).isNotEmpty) payload['unit'] = t(unitController);
    if (t(formatHintController).isNotEmpty) {
      payload['formatHint'] = t(formatHintController);
    }
    if (t(ownerController).isNotEmpty) payload['owner'] = t(ownerController);
    if (tags.isNotEmpty) payload['tags'] = List<String>.from(tags);
    return payload;
  }

  void dispose() {
    keyController.dispose();
    nameController.dispose();
    descriptionController.dispose();
    datasetKeyController.dispose();
    fieldKeyController.dispose();
    unitController.dispose();
    formatHintController.dispose();
    ownerController.dispose();
  }
}
