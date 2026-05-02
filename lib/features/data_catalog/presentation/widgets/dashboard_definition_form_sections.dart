import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import 'dashboard_definition_form_controls.dart';
import 'dashboard_definition_form_models.dart';
import 'dashboard_definition_form_query_summary.dart';

class DashboardSectionFormState {
  DashboardSectionFormState({
    required this.keyController,
    required this.titleController,
    required this.descriptionController,
    required this.orderController,
  });

  factory DashboardSectionFormState.empty(int index) {
    return DashboardSectionFormState(
      keyController: TextEditingController(text: 'section_$index'),
      titleController: TextEditingController(text: 'Secao $index'),
      descriptionController: TextEditingController(),
      orderController: TextEditingController(text: '$index'),
    );
  }

  factory DashboardSectionFormState.fromMap(Map<String, Object?> value) {
    return DashboardSectionFormState(
      keyController: TextEditingController(
        text: _readString(value, const ['key', 'sectionKey', 'id']),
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
    );
  }

  final TextEditingController keyController;
  final TextEditingController titleController;
  final TextEditingController descriptionController;
  final TextEditingController orderController;

  Map<String, Object?> toPayload() {
    return {
      'key': keyController.text.trim(),
      'title': titleController.text.trim(),
      if (descriptionController.text.trim().isNotEmpty)
        'description': descriptionController.text.trim(),
      'order': int.parse(orderController.text.trim()),
    };
  }

  void dispose() {
    keyController.dispose();
    titleController.dispose();
    descriptionController.dispose();
    orderController.dispose();
  }
}

class DashboardSectionsEditor extends StatelessWidget {
  const DashboardSectionsEditor({
    required this.sections,
    required this.onAdd,
    required this.onRemove,
    super.key,
  });

  final List<DashboardSectionFormState> sections;
  final VoidCallback onAdd;
  final ValueChanged<DashboardSectionFormState> onRemove;

  @override
  Widget build(BuildContext context) {
    return DashboardDefinitionFormBlock(
      title: 'Secoes',
      description:
          'Agrupamentos declarativos para organizar widgets no preview demo e no runtime futuro.',
      trailing: DelfosButton(
        label: 'Adicionar secao',
        icon: Icons.add,
        variant: DelfosButtonVariant.secondary,
        onPressed: onAdd,
      ),
      children: [
        if (sections.isEmpty)
          const DashboardDefinitionSummaryBox(
            icon: Icons.info_outline,
            children: [
              Text('Nenhuma secao declarada.'),
              SizedBox(height: 4),
              Text('Adicione secoes para agrupar widgets no contrato.'),
            ],
          )
        else
          for (final section in sections)
            DashboardSectionEditor(
              state: section,
              onRemove: () => onRemove(section),
            ),
      ],
    );
  }
}

class DashboardSectionEditor extends StatelessWidget {
  const DashboardSectionEditor({
    required this.state,
    required this.onRemove,
    super.key,
  });

  final DashboardSectionFormState state;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return DashboardDefinitionEditorCard(
      title: 'Secao',
      onRemove: onRemove,
      child: Wrap(
        spacing: DelfosSpacing.md,
        runSpacing: DelfosSpacing.sm,
        children: [
          SizedBox(
            width: 190,
            child: TextFormField(
              controller: state.keyController,
              decoration: const InputDecoration(
                labelText: 'Key',
                helperText: 'Chave estavel da secao.',
              ),
              validator: validDashboardDefinitionStableKey,
            ),
          ),
          SizedBox(
            width: 240,
            child: TextFormField(
              controller: state.titleController,
              decoration: const InputDecoration(labelText: 'Titulo'),
              validator: requiredDashboardDefinitionText,
            ),
          ),
          SizedBox(
            width: 120,
            child: TextFormField(
              controller: state.orderController,
              decoration: const InputDecoration(
                labelText: 'Ordem',
                helperText: 'Ordenacao declarativa.',
              ),
              keyboardType: TextInputType.number,
              validator: validDashboardDefinitionOrder,
            ),
          ),
          SizedBox(
            width: 420,
            child: TextFormField(
              controller: state.descriptionController,
              decoration: const InputDecoration(labelText: 'Descricao'),
              validator: optionalDashboardDefinitionSafeText,
            ),
          ),
        ],
      ),
    );
  }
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
