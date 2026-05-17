import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import 'catalog_models.dart';

enum GovernanceFilter {
  all,
  active,
  draft,
  archived,
  withWarnings,
  withoutDescription,
  highQuality,
  lowQuality,
}

class _FilterOptionData {
  const _FilterOptionData({
    required this.label,
    required this.icon,
    required this.tone,
  });

  final String label;
  final IconData icon;
  final CatalogBadgeTone tone;
}

const _filterOptions = <GovernanceFilter, _FilterOptionData>{
  GovernanceFilter.all: _FilterOptionData(
    label: 'Todos',
    icon: Icons.select_all,
    tone: CatalogBadgeTone.neutral,
  ),
  GovernanceFilter.active: _FilterOptionData(
    label: 'Ativos',
    icon: Icons.check_circle,
    tone: CatalogBadgeTone.success,
  ),
  GovernanceFilter.draft: _FilterOptionData(
    label: 'Rascunhos',
    icon: Icons.edit_note,
    tone: CatalogBadgeTone.warning,
  ),
  GovernanceFilter.archived: _FilterOptionData(
    label: 'Arquivados',
    icon: Icons.archive,
    tone: CatalogBadgeTone.neutral,
  ),
  GovernanceFilter.withWarnings: _FilterOptionData(
    label: 'Com avisos',
    icon: Icons.warning_amber,
    tone: CatalogBadgeTone.danger,
  ),
  GovernanceFilter.withoutDescription: _FilterOptionData(
    label: 'Sem descrição',
    icon: Icons.description_outlined,
    tone: CatalogBadgeTone.warning,
  ),
  GovernanceFilter.highQuality: _FilterOptionData(
    label: 'Qualidade alta',
    icon: Icons.signal_cellular_alt,
    tone: CatalogBadgeTone.success,
  ),
  GovernanceFilter.lowQuality: _FilterOptionData(
    label: 'Qualidade baixa',
    icon: Icons.signal_cellular_alt_1_bar,
    tone: CatalogBadgeTone.danger,
  ),
};

class CatalogGovernanceFilters extends StatelessWidget {
  const CatalogGovernanceFilters({
    required this.selected,
    required this.onChanged,
    this.counts,
    this.compact = false,
    super.key,
  });

  final GovernanceFilter selected;
  final void Function(GovernanceFilter) onChanged;
  final Map<GovernanceFilter, int>? counts;
  final bool compact;

  // ---------------------------------------------------------------------------
  // Static helpers
  // ---------------------------------------------------------------------------

  static Map<GovernanceFilter, int> computeCounts<T>({
    required List<T> items,
    required String Function(T) getStatus,
    required String? Function(T) getDescription,
    required List<String> Function(T) getTags,
  }) {
    var active = 0, draft = 0, archived = 0, warnings = 0, noDesc = 0;
    for (final item in items) {
      final s = getStatus(item);
      if (s == 'active') active++;
      if (s == 'draft') draft++;
      if (s == 'archived') archived++;
      final d = getDescription(item);
      if (d == null || d.isEmpty) {
        noDesc++;
        warnings++;
      }
    }
    return {
      GovernanceFilter.all: items.length,
      GovernanceFilter.active: active,
      GovernanceFilter.draft: draft,
      GovernanceFilter.archived: archived,
      GovernanceFilter.withWarnings: warnings,
      GovernanceFilter.withoutDescription: noDesc,
    };
  }

  static bool matchesFilter<T>(
    GovernanceFilter filter,
    T item, {
    required String Function(T) getStatus,
    required String? Function(T) getDescription,
  }) {
    return switch (filter) {
      GovernanceFilter.all => true,
      GovernanceFilter.active => getStatus(item) == 'active',
      GovernanceFilter.draft => getStatus(item) == 'draft',
      GovernanceFilter.archived => getStatus(item) == 'archived',
      GovernanceFilter.withWarnings =>
        (getDescription(item)?.isEmpty ?? true),
      GovernanceFilter.withoutDescription =>
        (getDescription(item)?.isEmpty ?? true),
      GovernanceFilter.highQuality =>
        getStatus(item) == 'active' &&
            (getDescription(item)?.isNotEmpty ?? false),
      GovernanceFilter.lowQuality =>
        (getDescription(item)?.isEmpty ?? true) ||
            getStatus(item) == 'draft',
    };
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < GovernanceFilter.values.length; i++) ...[
            if (i > 0) const SizedBox(width: DelfosSpacing.xs),
            _GovernanceChip(
              filter: GovernanceFilter.values[i],
              isSelected: GovernanceFilter.values[i] == selected,
              count: counts?[GovernanceFilter.values[i]],
              compact: compact,
              isDark: isDark,
              onTap: () => onChanged(GovernanceFilter.values[i]),
            ),
          ],
        ],
      ),
    );
  }
}

class _GovernanceChip extends StatelessWidget {
  const _GovernanceChip({
    required this.filter,
    required this.isSelected,
    required this.count,
    required this.compact,
    required this.isDark,
    required this.onTap,
  });

  final GovernanceFilter filter;
  final bool isSelected;
  final int? count;
  final bool compact;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final option = _filterOptions[filter]!;

    final bgColor = isSelected
        ? (isDark ? DelfosColors.primaryDark : DelfosColors.primary)
        : Colors.transparent;

    final fgColor = isSelected
        ? (isDark ? DelfosColors.darkBackground : Colors.white)
        : (isDark ? DelfosColors.darkMutedText : DelfosColors.lightMutedText);

    final borderColor = isSelected
        ? Colors.transparent
        : (isDark ? DelfosColors.darkBorder : DelfosColors.lightBorder);

    final labelWeight = isSelected ? FontWeight.w600 : FontWeight.w500;

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(DelfosRadius.xl),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(DelfosRadius.xl),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: DelfosSpacing.sm,
            vertical: DelfosSpacing.xxs,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(DelfosRadius.xl),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                option.icon,
                size: DelfosIconSizes.xs,
                color: fgColor,
              ),
              const SizedBox(width: 4),
              Text(
                count != null
                    ? '${option.label} ($count)'
                    : option.label,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 12,
                  fontWeight: labelWeight,
                  color: fgColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
