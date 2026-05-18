import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../../../shared/widgets/semantic/dimension_card.dart';
import '../../../../shared/widgets/semantic/governance_status_badge.dart';
import '../../../../shared/widgets/semantic/semantic_type_badge.dart';
import '../../../../shared/widgets/semantic/semantic_warning_card.dart';
import 'semantic_dimension_form_state.dart';
import 'semantic_model_enums.dart';
import 'semantic_nested_key_validator.dart';
import 'semantic_tag_input.dart';

/// Inline editor card for a single declarative dimension. Edits metadata only —
/// no formula, no calculation, no SQL, no execution.
class SemanticDimensionEditor extends StatelessWidget {
  const SemanticDimensionEditor({
    required this.index,
    required this.state,
    required this.onChanged,
    required this.onRemove,
    super.key,
  });

  final int index;
  final DimensionFormState state;
  final VoidCallback onChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final warnings = dimensionWarnings(
      key: state.keyController.text.trim(),
      name: state.nameController.text.trim(),
      semanticType: state.semanticType,
      domain: state.domain,
      cardinalityHint: state.cardinalityHint,
    );

    return DelfosCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: DelfosSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'Dimensão ${index + 1}',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    SemanticTypeBadge(
                      semanticType: state.semanticType,
                      compact: true,
                    ),
                    GovernanceStatusBadge(status: state.status, compact: true),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Remover dimensão',
                icon: const Icon(Icons.delete_outline, size: 20),
                onPressed: onRemove,
              ),
            ],
          ),
          const SizedBox(height: DelfosSpacing.sm),
          DelfosInput(
            label: 'Key',
            controller: state.keyController,
            helperText: 'Minúsculas, números, "-" ou "_".',
            errorText: stableKeyError(state.keyController.text.trim()),
            onChanged: (_) => onChanged(),
          ),
          const SizedBox(height: DelfosSpacing.sm),
          DelfosInput(
            label: 'Nome',
            controller: state.nameController,
            onChanged: (_) => onChanged(),
          ),
          const SizedBox(height: DelfosSpacing.sm),
          DelfosInput(
            label: 'Descrição',
            controller: state.descriptionController,
            maxLines: 2,
            helperText: 'Texto declarativo. Não calcula nada.',
            onChanged: (_) => onChanged(),
          ),
          const SizedBox(height: DelfosSpacing.sm),
          Wrap(
            spacing: DelfosSpacing.md,
            runSpacing: DelfosSpacing.sm,
            children: [
              SizedBox(
                width: 220,
                child: DelfosSelect<String>(
                  label: 'Semantic type',
                  value: state.semanticType,
                  options: [
                    for (final t in semanticTypes)
                      DelfosSelectOption(value: t, label: t),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      state.semanticType = v;
                      onChanged();
                    }
                  },
                ),
              ),
              SizedBox(
                width: 220,
                child: DelfosSelect<String>(
                  label: 'Domínio',
                  value: state.domain,
                  options: [
                    for (final d in semanticDimensionDomains)
                      DelfosSelectOption(value: d, label: d),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      state.domain = v;
                      onChanged();
                    }
                  },
                ),
              ),
              SizedBox(
                width: 220,
                child: DelfosSelect<String>(
                  label: 'Cardinalidade',
                  value: state.cardinalityHint,
                  helperText:
                      'Cardinalidade é hint declarativo, não cálculo real.',
                  options: [
                    for (final c in semanticCardinalityHints)
                      DelfosSelectOption(value: c, label: c),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      state.cardinalityHint = v;
                      onChanged();
                    }
                  },
                ),
              ),
              SizedBox(
                width: 220,
                child: DelfosSelect<String>(
                  label: 'Status',
                  value: state.status,
                  options: [
                    for (final s in semanticModelStatuses)
                      DelfosSelectOption(value: s, label: s),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      state.status = v;
                      onChanged();
                    }
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: DelfosSpacing.sm),
          Wrap(
            spacing: DelfosSpacing.md,
            runSpacing: DelfosSpacing.sm,
            children: [
              SizedBox(
                width: 220,
                child: DelfosInput(
                  label: 'Dataset key',
                  controller: state.datasetKeyController,
                  onChanged: (_) => onChanged(),
                ),
              ),
              SizedBox(
                width: 220,
                child: DelfosInput(
                  label: 'Field key',
                  controller: state.fieldKeyController,
                  onChanged: (_) => onChanged(),
                ),
              ),
              SizedBox(
                width: 220,
                child: DelfosInput(
                  label: 'Owner',
                  controller: state.ownerController,
                  onChanged: (_) => onChanged(),
                ),
              ),
            ],
          ),
          const SizedBox(height: DelfosSpacing.sm),
          SemanticTagInput(
            label: 'Tags',
            values: state.tags,
            onChanged: (next) {
              state.tags
                ..clear()
                ..addAll(next);
              onChanged();
            },
          ),
          const SizedBox(height: DelfosSpacing.sm),
          for (final warning in warnings)
            Padding(
              padding: const EdgeInsets.only(bottom: DelfosSpacing.xs),
              child: SemanticWarningCard(
                message: warning,
                severity: SemanticWarningSeverity.warning,
                compact: true,
              ),
            ),
          const SizedBox(height: DelfosSpacing.xs),
          Text('Preview', style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: DelfosSpacing.xxs),
          DimensionCard(
            name: state.nameController.text.trim().isEmpty
                ? 'Sem nome'
                : state.nameController.text.trim(),
            fieldKey: state.fieldKeyController.text.trim().isEmpty
                ? state.keyController.text.trim()
                : state.fieldKeyController.text.trim(),
            domainGroup: state.domain,
            cardinality: state.cardinalityHint,
            semanticType: state.semanticType,
            datasetName: state.datasetKeyController.text.trim().isEmpty
                ? null
                : state.datasetKeyController.text.trim(),
            status: state.status,
            description: state.descriptionController.text.trim().isEmpty
                ? null
                : state.descriptionController.text.trim(),
          ),
        ],
      ),
    );
  }
}
