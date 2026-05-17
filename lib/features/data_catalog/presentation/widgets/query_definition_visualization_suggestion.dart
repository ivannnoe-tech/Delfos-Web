import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import 'dashboard_definition_form_controls.dart';

/// Suggests a visualization type based on the declarative query structure.
///
/// Pure presentation — no execution or data access. The suggestion is
/// informational only and helps the user understand which chart type fits
/// their declared metrics, dimensions and time field configuration.
class QueryVisualizationSuggestion extends StatelessWidget {
  const QueryVisualizationSuggestion({
    required this.metricCount,
    required this.dimensionCount,
    required this.hasTimeField,
    super.key,
  });

  final int metricCount;
  final int dimensionCount;
  final bool hasTimeField;

  @override
  Widget build(BuildContext context) {
    final suggested = _suggestedType();

    return DashboardDefinitionFormBlock(
      title: 'Sugestao de visualizacao',
      description:
          'Baseada na estrutura declarativa. '
          'Somente informativa — sem execucao.',
      children: [
        Wrap(
          spacing: DelfosSpacing.sm,
          runSpacing: DelfosSpacing.sm,
          children: [
            _SuggestionCard(
              icon: Icons.speed,
              label: 'KPI',
              hint: '1 metrica',
              selected: suggested == _VisualizationType.kpi,
            ),
            _SuggestionCard(
              icon: Icons.show_chart,
              label: 'Serie temporal',
              hint: 'tempo + metrica',
              selected: suggested == _VisualizationType.timeseries,
            ),
            _SuggestionCard(
              icon: Icons.leaderboard,
              label: 'Ranking',
              hint: 'dimensao + metrica',
              selected: suggested == _VisualizationType.ranking,
            ),
            _SuggestionCard(
              icon: Icons.table_chart,
              label: 'Tabela',
              hint: 'multi-dimensao',
              selected: suggested == _VisualizationType.table,
            ),
          ],
        ),
      ],
    );
  }

  _VisualizationType _suggestedType() {
    if (metricCount == 0) return _VisualizationType.table;
    if (metricCount == 1 && dimensionCount == 0) return _VisualizationType.kpi;
    if (hasTimeField) return _VisualizationType.timeseries;
    if (dimensionCount == 1) return _VisualizationType.ranking;
    return _VisualizationType.table;
  }
}

enum _VisualizationType { kpi, timeseries, ranking, table }

class _SuggestionCard extends StatelessWidget {
  const _SuggestionCard({
    required this.icon,
    required this.label,
    required this.hint,
    required this.selected,
  });

  final IconData icon;
  final String label;
  final String hint;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;

    final backgroundColor = selected
        ? (dark ? DelfosColors.primary50Dark : DelfosColors.primary50)
        : colors.surface;
    final borderColor = selected ? colors.primary : colors.outlineVariant;
    final borderWidth = selected ? 2.0 : 1.0;
    final iconColor = selected ? colors.primary : colors.onSurfaceVariant;
    final labelColor = selected ? colors.primary : colors.onSurface;

    return SizedBox(
      width: 120,
      height: 80,
      child: Container(
        decoration: BoxDecoration(
          color: backgroundColor,
          border: Border.all(color: borderColor, width: borderWidth),
          borderRadius: BorderRadius.circular(DelfosRadius.md),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: DelfosIconSizes.lg, color: iconColor),
            const SizedBox(height: DelfosSpacing.xxs),
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: labelColor,
                fontWeight: DelfosTypography.labelWeight,
              ),
            ),
            Text(
              hint,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
