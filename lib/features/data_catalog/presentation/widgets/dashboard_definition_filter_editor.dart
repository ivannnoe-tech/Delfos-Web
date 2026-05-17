import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import 'dashboard_definition_filter_state.dart';
import 'dashboard_definition_form_controls.dart';
import 'dashboard_definition_form_models.dart';
import 'dashboard_definition_form_query_summary.dart';

/// Visual list editor for declarative dashboard filters.
///
/// Replaces the former JSON textarea with structured per-filter cards inside a
/// [DashboardDefinitionFormBlock].
class DashboardFilterListEditor extends StatelessWidget {
  const DashboardFilterListEditor({
    required this.filters,
    required this.onAdd,
    required this.onRemove,
    required this.onChanged,
    super.key,
  });

  final List<DashboardFilterFormState> filters;
  final VoidCallback onAdd;
  final ValueChanged<DashboardFilterFormState> onRemove;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return DashboardDefinitionFormBlock(
      title: 'Filtros globais',
      description:
          'Filtros declarativos aplicaveis a widgets do dashboard. '
          'Somente contrato — sem propagacao real nesta fase.',
      trailing: DelfosButton(
        label: 'Adicionar filtro',
        icon: Icons.add,
        variant: DelfosButtonVariant.secondary,
        onPressed: onAdd,
      ),
      children: [
        if (filters.isEmpty)
          const DashboardDefinitionSummaryBox(
            icon: Icons.info_outline,
            children: [
              Text(
                'Nenhum filtro declarado. Adicione filtros para definir '
                'criterios reutilizaveis.',
              ),
            ],
          )
        else
          for (final filter in filters)
            _DashboardFilterEditor(
              state: filter,
              onRemove: () => onRemove(filter),
              onChanged: onChanged,
            ),
      ],
    );
  }
}

/// Editor card for a single declarative filter.
class _DashboardFilterEditor extends StatelessWidget {
  const _DashboardFilterEditor({
    required this.state,
    required this.onRemove,
    required this.onChanged,
  });

  final DashboardFilterFormState state;
  final VoidCallback onRemove;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return DashboardDefinitionEditorCard(
      title: 'Filtro',
      onRemove: onRemove,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
                    helperText: 'Chave estavel do filtro.',
                  ),
                  validator: validDashboardDefinitionStableKey,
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
                  validator: requiredDashboardDefinitionText,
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
                  validator: requiredDashboardDefinitionText,
                  onChanged: (_) => onChanged(),
                ),
              ),
            ],
          ),
          const SizedBox(height: DelfosSpacing.sm),
          // Row 2 — Operator, Required
          Wrap(
            spacing: DelfosSpacing.md,
            runSpacing: DelfosSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 160,
                child: DashboardDefinitionSelectField(
                  label: 'Operador',
                  value: state.operator,
                  values: dashboardFilterOperators,
                  onChanged: (value) {
                    state.operator = value;
                    onChanged();
                  },
                ),
              ),
              DelfosCheckbox(
                label: 'Obrigatorio',
                value: state.required_,
                onChanged: (value) {
                  state.required_ = value;
                  onChanged();
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
