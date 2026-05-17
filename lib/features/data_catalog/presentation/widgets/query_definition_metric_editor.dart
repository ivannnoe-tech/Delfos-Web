import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import 'dashboard_definition_form_controls.dart';
import 'dashboard_definition_form_query_summary.dart';
import 'query_definition_form_models.dart';
import 'query_definition_metric_state.dart';

/// Visual list editor for query definition metrics.
///
/// Replaces the former JSON textarea with structured per-metric cards inside a
/// [DashboardDefinitionFormBlock].
class QueryMetricListEditor extends StatelessWidget {
  const QueryMetricListEditor({
    required this.metrics,
    required this.onAdd,
    required this.onRemove,
    required this.onChanged,
    super.key,
  });

  final List<QueryMetricFormState> metrics;
  final VoidCallback onAdd;
  final ValueChanged<QueryMetricFormState> onRemove;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return DashboardDefinitionFormBlock(
      title: 'Metricas',
      description:
          'Indicadores numericos da analise. Cada metrica define um '
          'campo, agregacao e formato.',
      trailing: DelfosButton(
        label: 'Adicionar metrica',
        icon: Icons.add,
        variant: DelfosButtonVariant.secondary,
        onPressed: onAdd,
      ),
      children: [
        if (metrics.isEmpty)
          const DashboardDefinitionSummaryBox(
            icon: Icons.info_outline,
            children: [
              Text(
                'Nenhuma metrica declarada. Adicione metricas como '
                'Receita, Ticket Medio, Quantidade.',
              ),
            ],
          )
        else
          for (final metric in metrics)
            _QueryMetricEditor(
              state: metric,
              onRemove: () => onRemove(metric),
              onChanged: onChanged,
            ),
      ],
    );
  }
}

/// Editor card for a single query metric.
class _QueryMetricEditor extends StatelessWidget {
  const _QueryMetricEditor({
    required this.state,
    required this.onRemove,
    required this.onChanged,
  });

  final QueryMetricFormState state;
  final VoidCallback onRemove;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DashboardDefinitionEditorCard(
      title: 'Metrica',
      onRemove: onRemove,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header — icon + label + aggregation badge
          _MetricHeader(state: state, theme: theme),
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
                    helperText: 'Chave estavel da metrica.',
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
          // Row 2 — Aggregation, Format
          Wrap(
            spacing: DelfosSpacing.md,
            runSpacing: DelfosSpacing.sm,
            children: [
              SizedBox(
                width: 180,
                child: DashboardDefinitionSelectField(
                  label: 'Agregacao',
                  value: state.aggregation,
                  values: queryMetricAggregations,
                  onChanged: (value) {
                    state.aggregation = value;
                    onChanged();
                  },
                ),
              ),
              SizedBox(
                width: 180,
                child: DashboardDefinitionSelectField(
                  label: 'Formato',
                  value: state.format,
                  values: queryMetricFormats,
                  onChanged: (value) {
                    state.format = value;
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

/// Compact header row showing the metric icon, current label and aggregation
/// badge — gives a quick visual summary of the metric being edited.
class _MetricHeader extends StatelessWidget {
  const _MetricHeader({required this.state, required this.theme});

  final QueryMetricFormState state;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final label = state.labelController.text.trim();
    final displayLabel =
        label.isEmpty ? state.keyController.text.trim() : label;

    return Row(
      children: [
        const CatalogIconWrap(
          icon: Icons.bar_chart,
          tone: CatalogBadgeTone.primary,
          size: 32,
        ),
        const SizedBox(width: DelfosSpacing.sm),
        Expanded(
          child: Text(
            displayLabel.isEmpty ? 'Nova metrica' : displayLabel,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: DelfosTypography.titleWeight,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: DelfosSpacing.sm),
        CatalogBadge(
          label: queryMetricAggregationLabel(state.aggregation),
          tone: CatalogBadgeTone.success,
          compact: true,
        ),
      ],
    );
  }
}
