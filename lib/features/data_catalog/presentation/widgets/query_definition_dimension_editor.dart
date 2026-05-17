import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import 'dashboard_definition_form_controls.dart';
import 'dashboard_definition_form_query_summary.dart';
import 'query_definition_dimension_state.dart';
import 'query_definition_form_models.dart';

/// Visual list editor for query definition dimensions.
///
/// Replaces the former JSON textarea with structured per-dimension cards
/// inside a [DashboardDefinitionFormBlock].
class QueryDimensionListEditor extends StatelessWidget {
  const QueryDimensionListEditor({
    required this.dimensions,
    required this.onAdd,
    required this.onRemove,
    required this.onChanged,
    super.key,
  });

  final List<QueryDimensionFormState> dimensions;
  final VoidCallback onAdd;
  final ValueChanged<QueryDimensionFormState> onRemove;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return DashboardDefinitionFormBlock(
      title: 'Dimensoes',
      description:
          'Eixos de agrupamento da analise. Cada dimensao define '
          'como os dados sao organizados.',
      trailing: DelfosButton(
        label: 'Adicionar dimensao',
        icon: Icons.add,
        variant: DelfosButtonVariant.secondary,
        onPressed: onAdd,
      ),
      children: [
        if (dimensions.isEmpty)
          const DashboardDefinitionSummaryBox(
            icon: Icons.info_outline,
            children: [
              Text(
                'Nenhuma dimensao declarada. Adicione dimensoes como '
                'Cidade, Categoria, Periodo.',
              ),
            ],
          )
        else
          for (final dimension in dimensions)
            _QueryDimensionEditor(
              state: dimension,
              onRemove: () => onRemove(dimension),
              onChanged: onChanged,
            ),
      ],
    );
  }
}

/// Editor card for a single query dimension.
class _QueryDimensionEditor extends StatelessWidget {
  const _QueryDimensionEditor({
    required this.state,
    required this.onRemove,
    required this.onChanged,
  });

  final QueryDimensionFormState state;
  final VoidCallback onRemove;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DashboardDefinitionEditorCard(
      title: 'Dimensao',
      onRemove: onRemove,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header — icon + label + type badge
          _DimensionHeader(state: state, theme: theme),
          const SizedBox(height: DelfosSpacing.sm),
          // Row 1 — Key, Label, Field
          Wrap(
            spacing: DelfosSpacing.md,
            runSpacing: DelfosSpacing.sm,
            children: [
              SizedBox(
                width: 160,
                child: TextFormField(
                  controller: state.keyController,
                  decoration: const InputDecoration(
                    labelText: 'Key',
                    helperText: 'Chave estavel da dimensao.',
                  ),
                  validator: validQueryDefinitionStableKey,
                  onChanged: (_) => onChanged(),
                ),
              ),
              SizedBox(
                width: 200,
                child: TextFormField(
                  controller: state.labelController,
                  decoration: const InputDecoration(
                    labelText: 'Label',
                    helperText: 'Rotulo exibido ao usuario.',
                  ),
                  validator: requiredQueryDefinitionText,
                  onChanged: (_) => onChanged(),
                ),
              ),
              SizedBox(
                width: 200,
                child: TextFormField(
                  controller: state.fieldController,
                  decoration: const InputDecoration(
                    labelText: 'Campo',
                    helperText: 'Campo de referencia na fonte.',
                  ),
                  validator: requiredQueryDefinitionText,
                  onChanged: (_) => onChanged(),
                ),
              ),
            ],
          ),
          const SizedBox(height: DelfosSpacing.sm),
          // Row 2 — Type
          Wrap(
            spacing: DelfosSpacing.md,
            runSpacing: DelfosSpacing.sm,
            children: [
              SizedBox(
                width: 180,
                child: DashboardDefinitionSelectField(
                  label: 'Tipo',
                  value: state.type,
                  values: queryDimensionTypes,
                  onChanged: (value) {
                    state.type = value;
                    onChanged();
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Compact header row showing the dimension icon, current label and type
/// badge — gives a quick visual summary of the dimension being edited.
class _DimensionHeader extends StatelessWidget {
  const _DimensionHeader({required this.state, required this.theme});

  final QueryDimensionFormState state;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final label = state.labelController.text.trim();
    final displayLabel =
        label.isEmpty ? state.keyController.text.trim() : label;

    return Row(
      children: [
        const CatalogIconWrap(
          icon: Icons.straighten,
          tone: CatalogBadgeTone.info,
          size: 32,
        ),
        const SizedBox(width: DelfosSpacing.sm),
        Expanded(
          child: Text(
            displayLabel.isEmpty ? 'Nova dimensao' : displayLabel,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: DelfosTypography.titleWeight,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: DelfosSpacing.sm),
        CatalogBadge(
          label: queryDimensionTypeLabel(state.type),
          tone: CatalogBadgeTone.info,
          compact: true,
        ),
      ],
    );
  }
}
