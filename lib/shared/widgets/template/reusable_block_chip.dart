import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';

/// Kinds of reusable building blocks an asset can expose.
///
/// UX foundation only — there is no block engine behind these chips.
enum ReusableBlockKind {
  kpi,
  ranking,
  timeSeries,
  table,
  filterGroup,
  reportSection,
  dashboardSection,
}

class _BlockMapping {
  const _BlockMapping(this.label, this.icon, this.usage);
  final String label;
  final IconData icon;
  final String usage;
}

const _blockMap = <ReusableBlockKind, _BlockMapping>{
  ReusableBlockKind.kpi: _BlockMapping(
    'KPI card',
    Icons.speed_outlined,
    'Pode ser usado em dashboards e relatórios futuros.',
  ),
  ReusableBlockKind.ranking: _BlockMapping(
    'Ranking',
    Icons.leaderboard_outlined,
    'Reaproveitável em dashboards comparativos.',
  ),
  ReusableBlockKind.timeSeries: _BlockMapping(
    'Série temporal',
    Icons.show_chart_outlined,
    'Reaproveitável em análises de tendência.',
  ),
  ReusableBlockKind.table: _BlockMapping(
    'Tabela',
    Icons.table_chart_outlined,
    'Reaproveitável em relatórios detalhados.',
  ),
  ReusableBlockKind.filterGroup: _BlockMapping(
    'Grupo de filtros',
    Icons.filter_alt_outlined,
    'Reaproveitável para padronizar filtros.',
  ),
  ReusableBlockKind.reportSection: _BlockMapping(
    'Seção de relatório',
    Icons.article_outlined,
    'Reaproveitável em novos relatórios.',
  ),
  ReusableBlockKind.dashboardSection: _BlockMapping(
    'Seção de dashboard',
    Icons.dashboard_outlined,
    'Reaproveitável em novos dashboards.',
  ),
};

/// Compact chip marking a structure as a reusable block.
class ReusableBlockChip extends StatelessWidget {
  const ReusableBlockChip({
    required this.kind,
    this.count,
    this.compact = false,
    super.key,
  });

  final ReusableBlockKind kind;

  /// Optional quantity of this block present in the asset.
  final int? count;

  final bool compact;

  static String labelFor(ReusableBlockKind kind) => _blockMap[kind]!.label;

  @override
  Widget build(BuildContext context) {
    final mapping = _blockMap[kind]!;
    final brightness = Theme.of(context).brightness;
    final dark = brightness == Brightness.dark;
    final fg = dark ? DelfosColors.secondaryDark : DelfosColors.secondary;
    final bg =
        dark ? DelfosColors.darkSurfaceMuted : DelfosColors.lightSurfaceMuted;
    final label = count != null ? '${mapping.label} · $count' : mapping.label;

    return Tooltip(
      message: mapping.usage,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? DelfosSpacing.xs : DelfosSpacing.sm,
          vertical: 4,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(DelfosRadius.sm),
          border: Border.all(color: fg.withValues(alpha: 0.32)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(mapping.icon, size: DelfosIconSizes.xs, color: fg),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: fg,
                fontSize: compact ? 11 : 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
