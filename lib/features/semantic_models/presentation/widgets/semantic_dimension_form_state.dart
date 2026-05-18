import 'package:flutter/widgets.dart';

import 'semantic_model_enums.dart';

/// Mutable editor state for a single declarative dimension.
class DimensionFormState {
  DimensionFormState._({
    required this.keyController,
    required this.nameController,
    required this.descriptionController,
    required this.datasetKeyController,
    required this.fieldKeyController,
    required this.ownerController,
    required this.semanticType,
    required this.domain,
    required this.cardinalityHint,
    required this.status,
    required this.tags,
  });

  factory DimensionFormState.empty() {
    return DimensionFormState._(
      keyController: TextEditingController(),
      nameController: TextEditingController(),
      descriptionController: TextEditingController(),
      datasetKeyController: TextEditingController(),
      fieldKeyController: TextEditingController(),
      ownerController: TextEditingController(),
      semanticType: 'unknown',
      domain: semanticDimensionDomains.first,
      cardinalityHint: 'unknown',
      status: semanticModelStatuses.first,
      tags: <String>[],
    );
  }

  factory DimensionFormState.fromMap(Map<String, Object?> map) {
    String text(String k) => (map[k] as String?)?.trim() ?? '';
    List<String> list(String k) =>
        (map[k] as List?)?.whereType<String>().toList() ?? <String>[];
    String oneOf(String k, List<String> allowed, String fallback) {
      final v = text(k);
      return allowed.contains(v) ? v : fallback;
    }

    final state = DimensionFormState.empty();
    state.keyController.text = text('key');
    state.nameController.text = text('name');
    state.descriptionController.text = text('description');
    state.datasetKeyController.text = text('datasetKey');
    state.fieldKeyController.text = text('fieldKey');
    state.ownerController.text = text('owner');
    state.semanticType = oneOf('semanticType', semanticTypes, 'unknown');
    state.domain = oneOf(
      'domain',
      semanticDimensionDomains,
      semanticDimensionDomains.first,
    );
    state.cardinalityHint =
        oneOf('cardinalityHint', semanticCardinalityHints, 'unknown');
    state.status =
        oneOf('status', semanticModelStatuses, semanticModelStatuses.first);
    state.tags
      ..clear()
      ..addAll(list('tags'));
    return state;
  }

  final TextEditingController keyController;
  final TextEditingController nameController;
  final TextEditingController descriptionController;
  final TextEditingController datasetKeyController;
  final TextEditingController fieldKeyController;
  final TextEditingController ownerController;
  String semanticType;
  String domain;
  String cardinalityHint;
  String status;
  final List<String> tags;

  Map<String, Object?> toPayload() {
    String t(TextEditingController c) => c.text.trim();
    final payload = <String, Object?>{
      'key': t(keyController),
      'name': t(nameController),
      'semanticType': semanticType,
      'domain': domain,
      'cardinalityHint': cardinalityHint,
      'status': status,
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
    ownerController.dispose();
  }
}
