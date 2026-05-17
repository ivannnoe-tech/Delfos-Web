import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../domain/dataset.dart';
import 'dashboard_definition_form_controls.dart';
import 'query_definition_form_dataset_summary.dart';
import 'query_definition_form_models.dart';

/// "Análise" tab of the query definition form drawer — dataset selection and
/// declarative identity fields. Stateless: controllers and selection state
/// are owned by the drawer.
class QueryDefinitionAnalysisTab extends StatelessWidget {
  const QueryDefinitionAnalysisTab({
    required this.datasets,
    required this.selectedDatasetId,
    required this.onDatasetChanged,
    required this.queryKeyController,
    required this.nameController,
    required this.descriptionController,
    required this.tagsController,
    required this.status,
    required this.type,
    required this.onStatusChanged,
    required this.onTypeChanged,
    super.key,
  });

  final List<Dataset> datasets;
  final String? selectedDatasetId;
  final ValueChanged<String?> onDatasetChanged;
  final TextEditingController queryKeyController;
  final TextEditingController nameController;
  final TextEditingController descriptionController;
  final TextEditingController tagsController;
  final String status;
  final String type;
  final ValueChanged<String> onStatusChanged;
  final ValueChanged<String> onTypeChanged;

  Dataset? _findDataset(String? id) {
    if (id == null || id.trim().isEmpty) return null;
    for (final ds in datasets) {
      if (ds.id == id) return ds;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final selectedDataset = _findDataset(selectedDatasetId);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(DelfosSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const QueryDefinitionScopeNotice(),
          const SizedBox(height: DelfosSpacing.md),
          QueryDefinitionDatasetSelector(
            datasets: datasets,
            selectedDatasetId: selectedDatasetId,
            onChanged: onDatasetChanged,
          ),
          const SizedBox(height: DelfosSpacing.sm),
          QueryDefinitionDatasetReadinessSummary(dataset: selectedDataset),
          const SizedBox(height: DelfosSpacing.md),
          DashboardDefinitionFormBlock(
            title: 'Identidade',
            description:
                'Campos estaveis usados para catalogo e referencia futura.',
            children: [
              TextFormField(
                controller: queryKeyController,
                decoration: const InputDecoration(
                  labelText: 'Query key',
                  helperText: 'Chave estavel, ex: receita_mensal.',
                ),
                validator: validQueryDefinitionStableKey,
              ),
              const SizedBox(height: DelfosSpacing.sm),
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Nome'),
                validator: requiredQueryDefinitionText,
              ),
              const SizedBox(height: DelfosSpacing.sm),
              TextFormField(
                controller: descriptionController,
                decoration: const InputDecoration(labelText: 'Descricao'),
                maxLines: 2,
                validator: optionalQueryDefinitionSafeText,
              ),
              const SizedBox(height: DelfosSpacing.sm),
              Wrap(
                spacing: DelfosSpacing.md,
                runSpacing: DelfosSpacing.sm,
                children: [
                  SizedBox(
                    width: 220,
                    child: DashboardDefinitionSelectField(
                      label: 'Status',
                      value: status,
                      values: queryDefinitionStatuses,
                      onChanged: onStatusChanged,
                    ),
                  ),
                  SizedBox(
                    width: 220,
                    child: DashboardDefinitionSelectField(
                      label: 'Tipo',
                      value: type,
                      values: queryDefinitionTypes,
                      onChanged: onTypeChanged,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: DelfosSpacing.sm),
              TextFormField(
                controller: tagsController,
                decoration: const InputDecoration(
                  labelText: 'Tags',
                  helperText: 'Separadas por virgula.',
                ),
                validator: validQueryDefinitionTags,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
