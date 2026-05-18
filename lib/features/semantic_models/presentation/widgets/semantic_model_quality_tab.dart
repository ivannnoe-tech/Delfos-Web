import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../../../shared/widgets/semantic/semantic_quality_indicator.dart';
import '../../../../shared/widgets/semantic/semantic_warning_card.dart';

/// "Qualidade / Preview" tab — a declarative summary. It counts declared
/// items and echoes editor warnings; it never scores execution.
class SemanticModelQualityTab extends StatelessWidget {
  const SemanticModelQualityTab({
    required this.measureCount,
    required this.dimensionCount,
    required this.glossaryCount,
    required this.warnings,
    super.key,
  });

  final int measureCount;
  final int dimensionCount;
  final int glossaryCount;
  final List<String> warnings;

  @override
  Widget build(BuildContext context) {
    final criteria = [
      QualityCriterion(label: 'Possui métricas', met: measureCount > 0),
      QualityCriterion(label: 'Possui dimensões', met: dimensionCount > 0),
      QualityCriterion(label: 'Possui glossário', met: glossaryCount > 0),
      QualityCriterion(label: 'Sem avisos pendentes', met: warnings.isEmpty),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(DelfosSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PhaseSafeNotice(
            kind: PhaseNoticeKind.metadataOnly,
            message: 'Resumo declarativo. Sem semantic engine, sem execução, '
                'sem cálculo de qualidade real.',
          ),
          const SizedBox(height: DelfosSpacing.md),
          Wrap(
            spacing: DelfosSpacing.md,
            runSpacing: DelfosSpacing.sm,
            children: [
              _CountTile(label: 'Métricas', value: measureCount),
              _CountTile(label: 'Dimensões', value: dimensionCount),
              _CountTile(label: 'Termos', value: glossaryCount),
            ],
          ),
          const SizedBox(height: DelfosSpacing.md),
          SemanticQualityIndicator(criteria: criteria, showChecklist: true),
          const SizedBox(height: DelfosSpacing.md),
          if (warnings.isEmpty)
            Text(
              'Nenhum aviso declarativo.',
              style: Theme.of(context).textTheme.bodySmall,
            )
          else
            for (final warning in warnings)
              Padding(
                padding: const EdgeInsets.only(bottom: DelfosSpacing.xs),
                child: SemanticWarningCard(
                  message: warning,
                  severity: SemanticWarningSeverity.warning,
                  compact: true,
                ),
              ),
        ],
      ),
    );
  }
}

class _CountTile extends StatelessWidget {
  const _CountTile({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DelfosCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$value', style: theme.textTheme.headlineSmall),
          Text(label, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
