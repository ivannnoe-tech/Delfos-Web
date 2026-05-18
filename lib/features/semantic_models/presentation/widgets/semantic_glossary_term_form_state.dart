import 'package:flutter/widgets.dart';

import 'semantic_model_enums.dart';

/// Mutable editor state for a single declarative glossary term.
class GlossaryTermFormState {
  GlossaryTermFormState._({
    required this.keyController,
    required this.nameController,
    required this.descriptionController,
    required this.ownerController,
    required this.domain,
    required this.status,
    required this.aliases,
    required this.relatedMeasureKeys,
    required this.relatedDimensionKeys,
    required this.tags,
  });

  factory GlossaryTermFormState.empty() {
    return GlossaryTermFormState._(
      keyController: TextEditingController(),
      nameController: TextEditingController(),
      descriptionController: TextEditingController(),
      ownerController: TextEditingController(),
      domain: semanticDimensionDomains.first,
      status: semanticModelStatuses.first,
      aliases: <String>[],
      relatedMeasureKeys: <String>[],
      relatedDimensionKeys: <String>[],
      tags: <String>[],
    );
  }

  factory GlossaryTermFormState.fromMap(Map<String, Object?> map) {
    String text(String k) => (map[k] as String?)?.trim() ?? '';
    List<String> list(String k) =>
        (map[k] as List?)?.whereType<String>().toList() ?? <String>[];
    String oneOf(String k, List<String> allowed, String fallback) {
      final v = text(k);
      return allowed.contains(v) ? v : fallback;
    }

    final state = GlossaryTermFormState.empty();
    state.keyController.text = text('key');
    state.nameController.text = text('name');
    state.descriptionController.text = text('description');
    state.ownerController.text = text('owner');
    state.domain = oneOf(
      'domain',
      semanticDimensionDomains,
      semanticDimensionDomains.first,
    );
    state.status =
        oneOf('status', semanticModelStatuses, semanticModelStatuses.first);
    state.aliases
      ..clear()
      ..addAll(list('aliases'));
    state.relatedMeasureKeys
      ..clear()
      ..addAll(list('relatedMeasureKeys'));
    state.relatedDimensionKeys
      ..clear()
      ..addAll(list('relatedDimensionKeys'));
    state.tags
      ..clear()
      ..addAll(list('tags'));
    return state;
  }

  final TextEditingController keyController;
  final TextEditingController nameController;
  final TextEditingController descriptionController;
  final TextEditingController ownerController;
  String domain;
  String status;
  final List<String> aliases;
  final List<String> relatedMeasureKeys;
  final List<String> relatedDimensionKeys;
  final List<String> tags;

  Map<String, Object?> toPayload() {
    String t(TextEditingController c) => c.text.trim();
    final payload = <String, Object?>{
      'key': t(keyController),
      'name': t(nameController),
      'domain': domain,
      'status': status,
    };
    if (t(descriptionController).isNotEmpty) {
      payload['description'] = t(descriptionController);
    }
    if (t(ownerController).isNotEmpty) payload['owner'] = t(ownerController);
    if (aliases.isNotEmpty) payload['aliases'] = List<String>.from(aliases);
    if (relatedMeasureKeys.isNotEmpty) {
      payload['relatedMeasureKeys'] = List<String>.from(relatedMeasureKeys);
    }
    if (relatedDimensionKeys.isNotEmpty) {
      payload['relatedDimensionKeys'] =
          List<String>.from(relatedDimensionKeys);
    }
    if (tags.isNotEmpty) payload['tags'] = List<String>.from(tags);
    return payload;
  }

  void dispose() {
    keyController.dispose();
    nameController.dispose();
    descriptionController.dispose();
    ownerController.dispose();
  }
}
