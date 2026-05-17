import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import 'dashboard_definition_form_controls.dart';
import 'dashboard_definition_form_models.dart';

/// Valid click behavior modes for a dashboard widget.
const dashboardClickModes = [
  'none',
  'cross_filter',
  'drill_down',
  'navigate',
  'url',
];

/// PT-BR label for each click mode.
String dashboardClickModeLabel(String mode) {
  return switch (mode) {
    'none' => 'Nenhuma acao',
    'cross_filter' => 'Cross-filter',
    'drill_down' => 'Drill-down',
    'navigate' => 'Navegar para dashboard',
    'url' => 'Abrir URL externa',
    _ => mode,
  };
}

/// Declarative click behavior editor for a single dashboard widget.
///
/// Allows picking a click mode and, when the mode requires a target,
/// shows the appropriate text field. All values are contract-only —
/// no runtime execution happens.
class DashboardClickBehaviorEditor extends StatelessWidget {
  const DashboardClickBehaviorEditor({
    required this.mode,
    required this.target,
    required this.onModeChanged,
    required this.onTargetChanged,
    super.key,
  });

  final String mode;
  final String? target;
  final ValueChanged<String> onModeChanged;
  final ValueChanged<String?> onTargetChanged;

  @override
  Widget build(BuildContext context) {
    return DashboardDefinitionFormBlock(
      title: 'Comportamento de clique',
      description: 'Acao declarativa quando o usuario clicar neste widget. '
          'Somente contrato — sem runtime real.',
      children: [
        Wrap(
          spacing: DelfosSpacing.xs,
          runSpacing: DelfosSpacing.xxs,
          children: const [
            CatalogBadge(
              label: 'Somente contrato',
              tone: CatalogBadgeTone.warning,
              compact: true,
            ),
            CatalogBadge(
              label: 'Runtime futuro',
              tone: CatalogBadgeTone.neutral,
              compact: true,
            ),
          ],
        ),
        const SizedBox(height: DelfosSpacing.sm),
        SizedBox(
          width: 240,
          child: DropdownButtonFormField<String>(
            initialValue: mode,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Modo de clique'),
            items: [
              for (final m in dashboardClickModes)
                DropdownMenuItem(
                  value: m,
                  child: Text(dashboardClickModeLabel(m)),
                ),
            ],
            onChanged: (value) {
              if (value != null) {
                onModeChanged(value);
              }
            },
          ),
        ),
        const SizedBox(height: DelfosSpacing.sm),
        AnimatedSize(
          duration: DelfosDurations.normal,
          curve: DelfosCurves.defaultCurve,
          alignment: Alignment.topLeft,
          child: mode == 'none'
              ? const SizedBox.shrink()
              : _TargetField(
                  key: ValueKey('click-target-$mode'),
                  mode: mode,
                  target: target,
                  onTargetChanged: onTargetChanged,
                ),
        ),
      ],
    );
  }
}

class _TargetField extends StatelessWidget {
  const _TargetField({
    required this.mode,
    required this.target,
    required this.onTargetChanged,
    super.key,
  });

  final String mode;
  final String? target;
  final ValueChanged<String?> onTargetChanged;

  @override
  Widget build(BuildContext context) {
    final (label, helper) = switch (mode) {
      'cross_filter' => (
          'Campo emissor',
          'Nome do campo que emite o valor de filtro.',
        ),
      'drill_down' => (
          'Dimensao destino',
          'Dimensao alvo para drill-down.',
        ),
      'navigate' => (
          'Dashboard key destino',
          'Key do dashboard de destino.',
        ),
      'url' => (
          'URL externa',
          'URL completa. Nao informe valores sensiveis.',
        ),
      _ => ('Alvo', ''),
    };

    return TextFormField(
      initialValue: target,
      decoration: InputDecoration(labelText: label, helperText: helper),
      validator: optionalDashboardDefinitionSafeText,
      onChanged: (value) {
        final normalized = value.trim();
        onTargetChanged(normalized.isEmpty ? null : normalized);
      },
    );
  }
}
