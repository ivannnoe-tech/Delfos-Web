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
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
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
              FilterChip(
                backgroundColor: colors.surfaceContainerLow,
                selectedColor:
                    colors.primary.withValues(alpha: DelfosOpacity.selected),
                label: Text(
                  _optionLabel(option),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                selected: option.value == selectedValue,
                onSelected: (_) => onSelected(option.value),
                showCheckmark: false,
                visualDensity: VisualDensity.compact,
                side: BorderSide(color: colors.outlineVariant),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(DelfosRadius.sm),
                ),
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
