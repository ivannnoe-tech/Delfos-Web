import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import 'catalog_models.dart';

class CatalogFilterChips extends StatelessWidget {
  const CatalogFilterChips({
    required this.label,
    required this.selectedValue,
    required this.options,
    required this.onSelected,
    super.key,
  });

  final String label;
  final String selectedValue;
  final List<CatalogFilterOption> options;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    // Active chip = solid `--primary-50` fill + primary border + primary text
    // (reference `.filter-chip.active`); resting = surface + hairline border.
    final selectedSurface = DelfosShellColors.navSelectedSurface(
      theme.brightness,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: colors.onSurfaceVariant,
            fontWeight: DelfosTypography.labelWeight,
          ),
        ),
        const SizedBox(height: DelfosSpacing.xs),
        Wrap(
          spacing: DelfosSpacing.xs,
          runSpacing: DelfosSpacing.xs,
          children: [
            for (final option in options)
              Builder(
                builder: (context) {
                  final selected = option.value == selectedValue;
                  final foreground =
                      selected ? colors.primary : colors.onSurface;

                  return FilterChip(
                    backgroundColor: colors.surface,
                    selectedColor: selectedSurface,
                    label: Text(
                      _optionLabel(option),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    labelStyle: theme.textTheme.labelMedium?.copyWith(
                      color: foreground,
                      fontWeight: DelfosTypography.labelWeight,
                    ),
                    selected: selected,
                    onSelected: (_) => onSelected(option.value),
                    showCheckmark: false,
                    visualDensity: VisualDensity.compact,
                    side: BorderSide(
                      color: selected ? colors.primary : colors.outlineVariant,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(DelfosRadius.sm),
                    ),
                  );
                },
              ),
          ],
        ),
      ],
    );
  }

  String _optionLabel(CatalogFilterOption option) {
    if (option.count == null) {
      return option.label;
    }

    return '${option.label} ${option.count}';
  }
}
