import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import 'dashboard_definition_form_controls.dart';
import 'query_definition_filter_sort_editor.dart';
import 'query_definition_filter_sort_state.dart';
import 'query_definition_form_models.dart';

/// "Filtros" tab of the query definition form drawer — declarative filters,
/// sorts and temporal configuration. Stateless: list state and controllers
/// are owned by the drawer.
class QueryDefinitionFiltersTab extends StatelessWidget {
  const QueryDefinitionFiltersTab({
    required this.filters,
    required this.sorts,
    required this.onAddFilter,
    required this.onRemoveFilter,
    required this.onAddSort,
    required this.onRemoveSort,
    required this.onChanged,
    required this.timeFieldController,
    required this.granularitiesController,
    required this.defaultLimitController,
    super.key,
  });

  final List<QueryFilterFormState> filters;
  final List<QuerySortFormState> sorts;
  final VoidCallback onAddFilter;
  final ValueChanged<QueryFilterFormState> onRemoveFilter;
  final VoidCallback onAddSort;
  final ValueChanged<QuerySortFormState> onRemoveSort;
  final VoidCallback onChanged;
  final TextEditingController timeFieldController;
  final TextEditingController granularitiesController;
  final TextEditingController defaultLimitController;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(DelfosSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          QueryFilterListEditor(
            filters: filters,
            onAdd: onAddFilter,
            onRemove: onRemoveFilter,
            onChanged: onChanged,
          ),
          const SizedBox(height: DelfosSpacing.md),
          QuerySortListEditor(
            sorts: sorts,
            onAdd: onAddSort,
            onRemove: onRemoveSort,
            onChanged: onChanged,
          ),
          const SizedBox(height: DelfosSpacing.md),
          DashboardDefinitionFormBlock(
            title: 'Tempo e limites',
            description: 'Configuracao temporal e de volume.',
            children: [
              TextFormField(
                controller: timeFieldController,
                decoration: const InputDecoration(
                  labelText: 'Campo temporal',
                  helperText: 'Nome logico; nao executa consulta real.',
                ),
                validator: optionalQueryDefinitionSafeText,
              ),
              const SizedBox(height: DelfosSpacing.sm),
              TextFormField(
                controller: granularitiesController,
                decoration: const InputDecoration(
                  labelText: 'Granularidades',
                  helperText:
                      'Separadas por virgula (hour, day, week, month, year).',
                ),
                validator: validQueryDefinitionGranularities,
              ),
              const SizedBox(height: DelfosSpacing.sm),
              SizedBox(
                width: 220,
                child: TextFormField(
                  controller: defaultLimitController,
                  decoration: const InputDecoration(
                    labelText: 'Limite padrao',
                    helperText: 'Opcional, 1 a 1000.',
                  ),
                  keyboardType: TextInputType.number,
                  validator: validQueryDefinitionDefaultLimit,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
