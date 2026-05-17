import 'package:flutter/material.dart';

import '../../../../shared/widgets/catalog/catalog_badge.dart';
import '../../../../shared/widgets/catalog/catalog_models.dart';

/// Governance badges for a query definition.
///
/// Displays the lifecycle status of the query alongside permanent semantic
/// markers (declarative, no real execution). All badges use [compact: true].
class QueryGovernanceBadges extends StatelessWidget {
  const QueryGovernanceBadges({
    required this.status,
    super.key,
  });

  final String status;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        _statusBadge(),
        const CatalogBadge(
          label: 'Declarativo',
          tone: CatalogBadgeTone.info,
          compact: true,
        ),
        const CatalogBadge(
          label: 'Sem execucao real',
          tone: CatalogBadgeTone.warning,
          compact: true,
        ),
      ],
    );
  }

  CatalogBadge _statusBadge() {
    return switch (status) {
      'draft' => const CatalogBadge(
          label: 'Draft',
          tone: CatalogBadgeTone.warning,
          icon: Icons.edit_note,
          compact: true,
        ),
      'active' => const CatalogBadge(
          label: 'Ativo',
          tone: CatalogBadgeTone.success,
          icon: Icons.check_circle_outline,
          compact: true,
        ),
      'inactive' => const CatalogBadge(
          label: 'Inativo',
          tone: CatalogBadgeTone.neutral,
          icon: Icons.pause_circle_outline,
          compact: true,
        ),
      'archived' => const CatalogBadge(
          label: 'Arquivado',
          tone: CatalogBadgeTone.neutral,
          icon: Icons.archive_outlined,
          compact: true,
        ),
      _ => CatalogBadge(
          label: status,
          tone: CatalogBadgeTone.neutral,
          compact: true,
        ),
    };
  }
}
