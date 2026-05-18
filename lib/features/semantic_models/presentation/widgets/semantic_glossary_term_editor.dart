import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../../../shared/widgets/semantic/glossary_chip.dart';
import '../../../../shared/widgets/semantic/governance_status_badge.dart';
import '../../../../shared/widgets/semantic/semantic_warning_card.dart';
import 'semantic_glossary_term_form_state.dart';
import 'semantic_model_enums.dart';
import 'semantic_nested_key_validator.dart';
import 'semantic_tag_input.dart';

/// Inline editor card for a single declarative glossary term. Edits metadata
/// only — no formula, no RAG, no embedding, no AI, no execution.
class SemanticGlossaryTermEditor extends StatelessWidget {
  const SemanticGlossaryTermEditor({
    required this.index,
    required this.state,
    required this.knownMeasureKeys,
    required this.knownDimensionKeys,
    required this.onChanged,
    required this.onRemove,
    super.key,
  });

  final int index;
  final GlossaryTermFormState state;
  final Set<String> knownMeasureKeys;
  final Set<String> knownDimensionKeys;
  final VoidCallback onChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final warnings = glossaryTermWarnings(
      key: state.keyController.text.trim(),
      name: state.nameController.text.trim(),
      description: state.descriptionController.text.trim(),
      aliases: state.aliases,
      relatedMeasureKeys: state.relatedMeasureKeys,
      relatedDimensionKeys: state.relatedDimensionKeys,
      knownMeasureKeys: knownMeasureKeys,
      knownDimensionKeys: knownDimensionKeys,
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
                      'Termo ${index + 1}',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    GovernanceStatusBadge(status: state.status, compact: true),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Remover termo',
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
            maxLines: 3,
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
          DelfosInput(
            label: 'Owner',
            controller: state.ownerController,
            onChanged: (_) => onChanged(),
          ),
          const SizedBox(height: DelfosSpacing.sm),
          SemanticTagInput(
            label: 'Aliases',
            values: state.aliases,
            helperText: 'Sinônimos declarativos.',
            onChanged: (next) {
              state.aliases
                ..clear()
                ..addAll(next);
              onChanged();
            },
          ),
          const SizedBox(height: DelfosSpacing.sm),
          SemanticTagInput(
            label: 'Related measure keys',
            values: state.relatedMeasureKeys,
            helperText: 'Keys de métricas relacionadas.',
            onChanged: (next) {
              state.relatedMeasureKeys
                ..clear()
                ..addAll(next);
              onChanged();
            },
          ),
          const SizedBox(height: DelfosSpacing.sm),
          SemanticTagInput(
            label: 'Related dimension keys',
            values: state.relatedDimensionKeys,
            helperText: 'Keys de dimensões relacionadas.',
            onChanged: (next) {
              state.relatedDimensionKeys
                ..clear()
                ..addAll(next);
              onChanged();
            },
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
          Text(
            'Glossário alimenta governança e IA futura, mas não ativa IA real.',
            style: Theme.of(context).textTheme.bodySmall,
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
          Wrap(
            spacing: DelfosSpacing.xs,
            children: [
              GlossaryChip(
                term: state.nameController.text.trim().isEmpty
                    ? 'Sem nome'
                    : state.nameController.text.trim(),
                description: state.descriptionController.text.trim().isEmpty
                    ? null
                    : state.descriptionController.text.trim(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
