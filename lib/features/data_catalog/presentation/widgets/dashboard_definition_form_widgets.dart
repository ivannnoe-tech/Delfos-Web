import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../domain/query_definition.dart';
import 'dashboard_definition_form_controls.dart';
import 'dashboard_definition_form_models.dart';
import 'dashboard_definition_form_query_summary.dart';
import 'dashboard_definition_form_sections.dart';
import 'dashboard_definition_form_widget_state.dart';
import 'dashboard_definition_click_behavior.dart';
import 'dashboard_definition_widget_preview.dart';

class DashboardWidgetsEditor extends StatelessWidget {
  const DashboardWidgetsEditor({
    required this.widgets,
    required this.sections,
    required this.queries,
    required this.onAdd,
    required this.onRemove,
    required this.onChanged,
    super.key,
  });

  final List<DashboardWidgetFormState> widgets;
  final List<DashboardSectionFormState> sections;
  final List<QueryDefinition> queries;
  final VoidCallback onAdd;
  final ValueChanged<DashboardWidgetFormState> onRemove;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return DashboardDefinitionFormBlock(
      title: 'Widgets',
      description:
          'Widgets declarativos consomem query definitions quando houver queryDefinitionId. Nao executam query real.',
      trailing: DelfosButton(
        label: 'Adicionar widget',
        icon: Icons.add,
        variant: DelfosButtonVariant.secondary,
        onPressed: onAdd,
      ),
      children: [
        if (widgets.isEmpty)
          const DashboardDefinitionSummaryBox(
            icon: Icons.info_outline,
            children: [
              Text('Nenhum widget declarado.'),
              SizedBox(height: 4),
              Text(
                'Adicione widgets KPI, Chart, Table, Ranking ou Text/Info conforme o contrato atual.',
              ),
            ],
          )
        else
          for (final widget in widgets)
            DashboardWidgetEditor(
              state: widget,
              sections: sections,
              queries: queries,
              onRemove: () => onRemove(widget),
              onChanged: onChanged,
            ),
      ],
    );
  }
}

class DashboardWidgetEditor extends StatelessWidget {
  const DashboardWidgetEditor({
    required this.state,
    required this.sections,
    required this.queries,
    required this.onRemove,
    required this.onChanged,
    super.key,
  });

  final DashboardWidgetFormState state;
  final List<DashboardSectionFormState> sections;
  final List<QueryDefinition> queries;
  final VoidCallback onRemove;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final sectionKeys = sections
        .map((section) => section.keyController.text.trim())
        .where((key) => key.isNotEmpty)
        .toList(growable: false);

    return DashboardDefinitionEditorCard(
      title: 'Widget',
      onRemove: onRemove,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DashboardDefinitionWidgetPreview(state: state),
          const SizedBox(height: DelfosSpacing.sm),
          Wrap(
            spacing: DelfosSpacing.md,
            runSpacing: DelfosSpacing.sm,
            children: [
              SizedBox(
                width: 190,
                child: TextFormField(
                  controller: state.keyController,
                  decoration: const InputDecoration(
                    labelText: 'Key',
                    helperText: 'Chave estavel do widget.',
                  ),
                  onChanged: (_) => onChanged(),
                  validator: validDashboardDefinitionStableKey,
                ),
              ),
              SizedBox(
                width: 240,
                child: TextFormField(
                  controller: state.titleController,
                  decoration: const InputDecoration(labelText: 'Titulo'),
                  onChanged: (_) => onChanged(),
                  validator: requiredDashboardDefinitionText,
                ),
              ),
              SizedBox(
                width: 190,
                child: _WidgetPresetSelectField(
                  value: state.preset,
                  onChanged: (value) {
                    state.applyPreset(value);
                    onChanged();
                  },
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
                width: 240,
                child: DashboardDefinitionNullableSelectField(
                  label: 'Secao',
                  value: _validSelectedSection(state.sectionKey, sectionKeys),
                  values: sectionKeys,
                  onChanged: (value) {
                    state.sectionKey = value;
                    onChanged();
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: DelfosSpacing.sm),
          Wrap(
            spacing: DelfosSpacing.xs,
            runSpacing: DelfosSpacing.xs,
            children: [
              CatalogBadge(
                label: 'Contrato: ${state.type}',
                tone: typeTone(state.type),
                compact: true,
              ),
              const CatalogBadge(
                label: 'Nao executa query real',
                tone: CatalogBadgeTone.warning,
                compact: true,
              ),
              const CatalogBadge(
                label: 'Runtime futuro',
                tone: CatalogBadgeTone.neutral,
                compact: true,
              ),
            ],
          ),
          const SizedBox(height: DelfosSpacing.sm),
          TextFormField(
            controller: state.descriptionController,
            decoration: const InputDecoration(labelText: 'Descricao'),
            onChanged: (_) => onChanged(),
            validator: optionalDashboardDefinitionSafeText,
          ),
          const SizedBox(height: DelfosSpacing.sm),
          DashboardDefinitionQuerySelector(
            key: ValueKey('${state.id}-${state.queryDefinitionId}'),
            queries: queries,
            selectedQueryDefinitionId: state.queryDefinitionId,
            onChanged: (value) {
              state.queryDefinitionId =
                  value == null || value.trim().isEmpty ? null : value;
              onChanged();
            },
          ),
          const SizedBox(height: DelfosSpacing.sm),
          DashboardDefinitionWidgetQuerySummary(
            queries: queries,
            queryDefinitionId: state.queryDefinitionId,
          ),
          const SizedBox(height: DelfosSpacing.sm),
          DashboardDefinitionFormBlock(
            title: 'Layout e posicao',
            description:
                'Campos opcionais do contrato para grid futuro; sem drag-and-drop nesta fase.',
            children: [
              _WidgetLayoutFields(state: state, onChanged: onChanged),
            ],
          ),
          const SizedBox(height: DelfosSpacing.sm),
          DashboardDefinitionFormBlock(
            title: 'Visualizacao declarativa',
            description:
                'Configuracao visual segura para preview demo e runtime futuro.',
            children: [
              _WidgetVisualizationFields(state: state, onChanged: onChanged),
            ],
          ),
          const SizedBox(height: DelfosSpacing.sm),
          DashboardClickBehaviorEditor(
            mode: state.clickMode,
            target: state.clickTarget,
            onModeChanged: (value) {
              state.clickMode = value;
              if (value == 'none') state.clickTarget = null;
              onChanged();
            },
            onTargetChanged: (value) {
              state.clickTarget = value;
              onChanged();
            },
          ),
          const SizedBox(height: DelfosSpacing.sm),
          DashboardDefinitionJsonField(
            controller: state.optionsController,
            label: 'Options seguros JSON',
            helper: 'Objeto declarativo. Chaves sensiveis serao omitidas.',
            validator: validDashboardDefinitionJsonObject,
          ),
        ],
      ),
    );
  }
}

class _WidgetPresetSelectField extends StatelessWidget {
  const _WidgetPresetSelectField({
    required this.value,
    required this.onChanged,
  });

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      isExpanded: true,
      decoration: const InputDecoration(
        labelText: 'Tipo foundation',
        helperText: 'Serializa para o contrato atual.',
      ),
      items: [
        for (final item in dashboardDefinitionWidgetPresets)
          DropdownMenuItem(
            value: item,
            child: Text(dashboardDefinitionWidgetPresetLabel(item)),
          ),
      ],
      onChanged: (value) {
        if (value != null) {
          onChanged(value);
        }
      },
    );
  }
}

class _WidgetLayoutFields extends StatelessWidget {
  const _WidgetLayoutFields({
    required this.state,
    required this.onChanged,
  });

  final DashboardWidgetFormState state;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: DelfosSpacing.md,
      runSpacing: DelfosSpacing.sm,
      children: [
        _SmallNumberField(
          controller: state.colsController,
          label: 'Cols',
          validator: validDashboardDefinitionOptionalSize,
        ),
        _SmallNumberField(
          controller: state.rowsController,
          label: 'Rows',
          validator: validDashboardDefinitionOptionalSize,
        ),
        _SmallNumberField(
          controller: state.xController,
          label: 'X',
          validator: validDashboardDefinitionOptionalPosition,
        ),
        _SmallNumberField(
          controller: state.yController,
          label: 'Y',
          validator: validDashboardDefinitionOptionalPosition,
        ),
        SizedBox(
          width: 170,
          child: DashboardDefinitionNullableSelectField(
            label: 'Chart type',
            value: state.chartType,
            values: dashboardDefinitionChartTypes,
            onChanged: (value) {
              state.chartType = value;
              onChanged();
            },
          ),
        ),
      ],
    );
  }
}

class _WidgetVisualizationFields extends StatelessWidget {
  const _WidgetVisualizationFields({
    required this.state,
    required this.onChanged,
  });

  final DashboardWidgetFormState state;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: DelfosSpacing.md,
      runSpacing: DelfosSpacing.sm,
      children: [
        _SafeTextField(
          controller: state.xFieldController,
          label: 'X field',
          onChanged: onChanged,
          width: 190,
        ),
        _SafeTextField(
          controller: state.yFieldsController,
          label: 'Y fields',
          helperText: 'Separados por virgula.',
          onChanged: onChanged,
          width: 220,
        ),
        _SafeTextField(
          controller: state.groupByController,
          label: 'Group by',
          onChanged: onChanged,
          width: 190,
        ),
        _SafeTextField(
          controller: state.formatController,
          label: 'Format',
          onChanged: onChanged,
          width: 160,
        ),
      ],
    );
  }
}

class _SmallNumberField extends StatelessWidget {
  const _SmallNumberField({
    required this.controller,
    required this.label,
    required this.validator,
  });

  final TextEditingController controller;
  final String label;
  final FormFieldValidator<String> validator;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 110,
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(labelText: label),
        keyboardType: TextInputType.number,
        validator: validator,
      ),
    );
  }
}

class _SafeTextField extends StatelessWidget {
  const _SafeTextField({
    required this.controller,
    required this.label,
    required this.width,
    required this.onChanged,
    this.helperText,
  });

  final TextEditingController controller;
  final String label;
  final String? helperText;
  final double width;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(labelText: label, helperText: helperText),
        onChanged: (_) => onChanged(),
        validator: optionalDashboardDefinitionSafeText,
      ),
    );
  }
}

String? _validSelectedSection(String? value, List<String> sectionKeys) {
  if (value == null || value.trim().isEmpty) {
    return null;
  }
  return sectionKeys.contains(value) ? value : null;
}
