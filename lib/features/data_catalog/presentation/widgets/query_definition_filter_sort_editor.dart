import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import 'dashboard_definition_form_controls.dart';
import 'query_definition_filter_sort_state.dart';
import 'query_definition_form_models.dart';

/// Visual list editor for declarative query filters.
///
/// Replaces the former JSON textarea with structured per-filter cards inside a
/// [DashboardDefinitionFormBlock].
class QueryFilterListEditor extends StatelessWidget {
  const QueryFilterListEditor({
    required this.filters,
    required this.onAdd,
    required this.onRemove,
    required this.onChanged,
    super.key,
  });

  final List<QueryFilterFormState> filters;
  final VoidCallback onAdd;
  final ValueChanged<QueryFilterFormState> onRemove;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return DashboardDefinitionFormBlock(
      title: 'Filtros',
      description:
          'Criterios de filtragem declarativos para a analise.',
      trailing: DelfosButton(
        label: 'Adicionar filtro',
        icon: Icons.add,
        variant: DelfosButtonVariant.secondary,
        onPressed: onAdd,
      ),
      children: [
        if (filters.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: DelfosSpacing.sm),
            child: Text(
              'Nenhum filtro declarado. Adicione filtros para definir '
              'criterios reutilizaveis.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          )
        else
          for (final filter in filters)
            _QueryFilterEditor(
              state: filter,
              onRemove: () => onRemove(filter),
              onChanged: onChanged,
            ),
      ],
    );
  }
}

/// Editor card for a single declarative query filter.
class _QueryFilterEditor extends StatelessWidget {
  const _QueryFilterEditor({
    required this.state,
    required this.onRemove,
    required this.onChanged,
  });

  final QueryFilterFormState state;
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
                width: 150,
                child: TextFormField(
                  controller: state.keyController,
                  decoration: const InputDecoration(
                    labelText: 'Key',
                    helperText: 'Chave estavel do filtro.',
                  ),
                  validator: validQueryDefinitionStableKey,
                  onChanged: (_) => onChanged(),
                ),
              ),
              SizedBox(
                width: 180,
                child: TextFormField(
                  controller: state.labelController,
                  decoration: const InputDecoration(
                    labelText: 'Label',
                    helperText: 'Rotulo exibido ao usuario.',
                  ),
                  validator: optionalQueryDefinitionSafeText,
                  onChanged: (_) => onChanged(),
                ),
              ),
              SizedBox(
                width: 180,
                child: TextFormField(
                  controller: state.fieldController,
                  decoration: const InputDecoration(
                    labelText: 'Campo',
                    helperText: 'Campo de referencia na fonte.',
                  ),
                  validator: optionalQueryDefinitionSafeText,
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
                width: 170,
                child: DashboardDefinitionSelectField(
                  label: 'Operador',
                  value: state.operator,
                  values: queryFilterOperators,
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

/// Visual list editor for declarative query sort clauses.
///
/// Each sort clause maps a field to a direction (ascending / descending).
class QuerySortListEditor extends StatelessWidget {
  const QuerySortListEditor({
    required this.sorts,
    required this.onAdd,
    required this.onRemove,
    required this.onChanged,
    super.key,
  });

  final List<QuerySortFormState> sorts;
  final VoidCallback onAdd;
  final ValueChanged<QuerySortFormState> onRemove;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return DashboardDefinitionFormBlock(
      title: 'Ordenacao',
      description: 'Ordem de exibicao dos resultados.',
      trailing: DelfosButton(
        label: 'Adicionar ordenacao',
        icon: Icons.add,
        variant: DelfosButtonVariant.secondary,
        onPressed: onAdd,
      ),
      children: [
        if (sorts.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: DelfosSpacing.sm),
            child: Text(
              'Nenhuma ordenacao declarada. Adicione clausulas para '
              'definir a ordem dos resultados.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          )
        else
          for (final sort in sorts)
            _QuerySortEditor(
              state: sort,
              onRemove: () => onRemove(sort),
              onChanged: onChanged,
            ),
      ],
    );
  }
}

/// Editor card for a single declarative sort clause.
class _QuerySortEditor extends StatelessWidget {
  const _QuerySortEditor({
    required this.state,
    required this.onRemove,
    required this.onChanged,
  });

  final QuerySortFormState state;
  final VoidCallback onRemove;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return DashboardDefinitionEditorCard(
      title: 'Ordenacao',
      onRemove: onRemove,
      child: Wrap(
        spacing: DelfosSpacing.md,
        runSpacing: DelfosSpacing.sm,
        children: [
          SizedBox(
            width: 220,
            child: TextFormField(
              controller: state.fieldController,
              decoration: const InputDecoration(
                labelText: 'Campo',
                helperText: 'Campo para ordenacao.',
              ),
              validator: optionalQueryDefinitionSafeText,
              onChanged: (_) => onChanged(),
            ),
          ),
          SizedBox(
            width: 150,
            child: DropdownButtonFormField<String>(
              initialValue: state.direction,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Direcao'),
              items: const [
                DropdownMenuItem(value: 'asc', child: Text('Crescente')),
                DropdownMenuItem(value: 'desc', child: Text('Decrescente')),
              ],
              onChanged: (value) {
                if (value != null) {
                  state.direction = value;
                  onChanged();
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
