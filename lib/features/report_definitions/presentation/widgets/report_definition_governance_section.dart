import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/semantic/certification_badge.dart';
import '../../../../shared/widgets/semantic/governance_status_badge.dart';
import '../../../../shared/widgets/semantic/ownership_badge.dart';
import '../../../../shared/widgets/semantic/semantic_lineage_view.dart';
import '../../../../shared/widgets/semantic/semantic_quality_indicator.dart';
import '../../../../shared/widgets/semantic/semantic_warning_card.dart';
import '../../domain/report_definition.dart';

/// Semantic governance content for the report definition detail panel.
///
/// Declarative metadata view only — no runtime, no real lineage engine.
class ReportDefinitionGovernanceSection extends StatelessWidget {
  const ReportDefinitionGovernanceSection({
    required this.definition,
    super.key,
  });

  final ReportDefinition definition;

  @override
  Widget build(BuildContext context) {
    final hasDescription =
        definition.description != null && definition.description!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          spacing: DelfosSpacing.xs,
          runSpacing: DelfosSpacing.xs,
          children: [
            GovernanceStatusBadge(status: definition.status),
            const OwnershipBadge(ownerName: null),
            const CertificationBadge(isCertified: false),
          ],
        ),
        const SizedBox(height: DelfosSpacing.md),
        SemanticQualityIndicator(
          criteria: [
            QualityCriterion(
              label: 'Nome definido',
              met: definition.name.isNotEmpty,
            ),
            QualityCriterion(
              label: 'Descrição preenchida',
              met: hasDescription,
            ),
            QualityCriterion(
              label: 'Status ativo',
              met: definition.status == 'active',
            ),
            QualityCriterion(
              label: 'Seções declaradas',
              met: definition.sectionCount > 0,
            ),
            QualityCriterion(
              label: 'Blocos declarados',
              met: definition.blockCount > 0,
            ),
            QualityCriterion(
              label: 'Tags definidas',
              met: definition.tags.isNotEmpty,
            ),
          ],
          showChecklist: true,
        ),
        const SizedBox(height: DelfosSpacing.md),
        SemanticLineageView(
          steps: [
            LineageStep(
              label: 'Query',
              icon: Icons.query_stats,
              isActive: definition.queryDefinitionId != null,
              sublabel: definition.queryDefinitionId != null
                  ? 'Vinculada'
                  : 'Não vinculada',
            ),
            LineageStep(
              label: 'Dashboard',
              icon: Icons.dashboard,
              isActive: definition.dashboardDefinitionId != null,
              sublabel: definition.dashboardDefinitionId != null
                  ? 'Vinculado'
                  : 'Não vinculado',
            ),
            const LineageStep(
              label: 'Relatório',
              icon: Icons.description,
              isActive: true,
              sublabel: 'Este relatório',
            ),
          ],
          compact: true,
        ),
        const SizedBox(height: DelfosSpacing.md),
        ...SemanticWarningCard.forEntity(
          description: definition.description,
          status: definition.status,
          tags: definition.tags,
        ),
      ],
    );
  }
}
