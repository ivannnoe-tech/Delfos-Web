import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../domain/dataset.dart';
import 'dashboard_definition_form_controls.dart';
import 'query_definition_form_models.dart';
import 'query_definition_governance_badges.dart';
import 'query_definition_summary_card.dart';
import 'query_definition_visualization_suggestion.dart';

/// "Resumo" tab of the query definition form drawer — declarative snapshot,
/// visualization suggestion and sanitized JSON fields. Stateless: controllers
/// and selection state are owned by the drawer.
class QueryDefinitionSummaryTab extends StatelessWidget {
  const QueryDefinitionSummaryTab({
    required this.status,
    required this.type,
    required this.datasets,
    required this.selectedDatasetId,
    required this.queryKeyController,
    required this.nameController,
    required this.timeFieldController,
    required this.granularitiesController,
    required this.metadataController,
    required this.settingsController,
    required this.metricCount,
    required this.dimensionCount,
    required this.filterCount,
    required this.sortCount,
    super.key,
  });

  final String status;
  final String type;
  final List<Dataset> datasets;
  final String? selectedDatasetId;
  final TextEditingController queryKeyController;
  final TextEditingController nameController;
  final TextEditingController timeFieldController;
  final TextEditingController granularitiesController;
  final TextEditingController metadataController;
  final TextEditingController settingsController;
  final int metricCount;
  final int dimensionCount;
  final int filterCount;
  final int sortCount;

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
    final timeField = timeFieldController.text.trim();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(DelfosSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          QueryGovernanceBadges(status: status),
          const SizedBox(height: DelfosSpacing.md),
          QueryDefinitionSummaryCard(
            queryKey: queryKeyController.text.trim(),
            name: nameController.text.trim(),
            datasetName: selectedDataset?.name,
            datasetKey: selectedDataset?.datasetKey,
            status: status,
            type: type,
            metricCount: metricCount,
            dimensionCount: dimensionCount,
            filterCount: filterCount,
            sortCount: sortCount,
            timeField: timeField.isEmpty ? null : timeField,
            granularities:
                queryDefinitionCsvValues(granularitiesController.text),
            hasDataset: selectedDataset != null,
          ),
          const SizedBox(height: DelfosSpacing.md),
          QueryVisualizationSuggestion(
            metricCount: metricCount,
            dimensionCount: dimensionCount,
            hasTimeField: timeField.isNotEmpty,
          ),
          const SizedBox(height: DelfosSpacing.md),
          DashboardDefinitionFormBlock(
            title: 'JSON seguro',
            description: 'Metadata e settings sanitizados.',
            children: [
              _JsonField(
                controller: metadataController,
                label: 'Metadata segura JSON',
                helper: 'Objeto declarativo.',
                validator: validQueryDefinitionJsonObject,
              ),
              _JsonField(
                controller: settingsController,
                label: 'Settings seguros JSON',
                helper: 'Nao informe segredo.',
                validator: validQueryDefinitionJsonObject,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _JsonField extends StatelessWidget {
  const _JsonField({
    required this.controller,
    required this.label,
    required this.helper,
    required this.validator,
  });

  final TextEditingController controller;
  final String label;
  final String helper;
  final FormFieldValidator<String> validator;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: DelfosSpacing.sm),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(labelText: label, helperText: helper),
        maxLines: 4,
        validator: validator,
      ),
    );
  }
}
