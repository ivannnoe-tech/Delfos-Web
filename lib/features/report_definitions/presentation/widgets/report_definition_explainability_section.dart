import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/explainability/asset_explanation_text.dart';
import '../../../../shared/widgets/explainability/asset_relationship_chips.dart';
import '../../../../shared/widgets/explainability/asset_trust_checklist.dart';
import '../../../../shared/widgets/explainability/governance_status_help.dart';
import '../../../../shared/widgets/explainability/review_readiness_card.dart';
import '../../../../shared/widgets/explainability/semantic_risk_explanation.dart';
import '../../../data_catalog/domain/dashboard_definition.dart';
import '../../../data_catalog/domain/query_definition.dart';
import '../../domain/report_definition.dart';

/// Explainability content for the report definition detail panel.
///
/// Deterministic, metadata-only summaries — no AI, no runtime.
class ReportDefinitionExplainabilitySection extends StatelessWidget {
  const ReportDefinitionExplainabilitySection({
    required this.definition,
    this.query,
    this.dashboard,
    super.key,
  });

  final ReportDefinition definition;
  final QueryDefinition? query;
  final DashboardDefinition? dashboard;

  @override
  Widget build(BuildContext context) {
    final hasDescription =
        definition.description != null && definition.description!.isNotEmpty;
    final hasQuery = definition.queryDefinitionId != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        AssetExplanationText(
          text: AssetExplanationText.forReport(
            name: definition.name,
            status: definition.status,
            blockCount: definition.blockCount,
            sectionCount: definition.sectionCount,
            queryName: query?.name,
            dashboardName: dashboard?.name,
            description: definition.description,
          ),
        ),
        const SizedBox(height: DelfosSpacing.md),
        AssetRelationshipChips(
          dependsOn: [
            AssetRelationshipChips.queryUsage(query != null ? 1 : 0),
            AssetRelationshipChips.dashboardUsage(dashboard != null ? 1 : 0),
          ],
          usedBy: const [],
        ),
        const SizedBox(height: DelfosSpacing.md),
        GovernanceStatusHelp(status: definition.status),
        const SizedBox(height: DelfosSpacing.md),
        AssetTrustChecklist(
          assetName: definition.name,
          criteria: [
            TrustCriterion(label: 'Descrição definida', met: hasDescription),
            TrustCriterion(
              label: 'Status ativo',
              met: definition.status == 'active',
            ),
            TrustCriterion(label: 'Query vinculada', met: hasQuery),
            TrustCriterion(
              label: 'Seções declaradas',
              met: definition.sectionCount > 0,
            ),
            TrustCriterion(
              label: 'Blocos declarados',
              met: definition.blockCount > 0,
            ),
            TrustCriterion(
              label: 'Tags definidas',
              met: definition.tags.isNotEmpty,
            ),
            TrustCriterion(
              label: 'Não deprecado',
              met: definition.status != 'deprecated' &&
                  definition.status != 'archived',
            ),
          ],
        ),
        const SizedBox(height: DelfosSpacing.md),
        ReviewReadinessCard(
          criteria: [
            ReadinessCriterion(
              label: 'Descrição preenchida',
              met: hasDescription,
              action: 'Adicione uma descrição',
            ),
            ReadinessCriterion(
              label: 'Status definido',
              met: definition.status != 'draft',
              action: 'Altere o status',
            ),
            ReadinessCriterion(
              label: 'Query vinculada',
              met: hasQuery,
              action: 'Vincule uma query',
            ),
            ReadinessCriterion(
              label: 'Seções declaradas',
              met: definition.sectionCount > 0,
              action: 'Defina seções',
            ),
            ReadinessCriterion(
              label: 'Blocos declarados',
              met: definition.blockCount > 0,
              action: 'Adicione blocos',
            ),
            ReadinessCriterion(
              label: 'Tags definidas',
              met: definition.tags.isNotEmpty,
              action: 'Adicione tags',
            ),
          ],
        ),
        const SizedBox(height: DelfosSpacing.md),
        SemanticRiskExplanation(
          risks: SemanticRiskExplanation.forEntity(
            description: definition.description,
            status: definition.status,
            tags: definition.tags,
          ),
        ),
      ],
    );
  }
}
