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
              _BounceChip(
                option: option,
                selected: option.value == selectedValue,
                selectedSurface: selectedSurface,
                onSelected: () => onSelected(option.value),
                optionLabel: _optionLabel(option),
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

class _BounceChip extends StatefulWidget {
  const _BounceChip({
    required this.option,
    required this.selected,
    required this.selectedSurface,
    required this.onSelected,
    required this.optionLabel,
  });

  final CatalogFilterOption option;
  final bool selected;
  final Color selectedSurface;
  final VoidCallback onSelected;
  final String optionLabel;

  @override
  State<_BounceChip> createState() => _BounceChipState();
}

class _BounceChipState extends State<_BounceChip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: DelfosDurations.fast,
    );
    _scale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.05), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.05, end: 1.0), weight: 50),
    ]).animate(
      CurvedAnimation(
        parent: _controller,
        curve: DelfosCurves.defaultCurve,
      ),
    );
  }

  @override
  void didUpdateWidget(covariant _BounceChip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selected != widget.selected) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final foreground = widget.selected ? colors.primary : colors.onSurface;

    return ScaleTransition(
      scale: _scale,
      child: FilterChip(
        backgroundColor: colors.surface,
        selectedColor: widget.selectedSurface,
        label: Text(
          widget.optionLabel,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        labelStyle: theme.textTheme.labelMedium?.copyWith(
          color: foreground,
          fontWeight: DelfosTypography.labelWeight,
        ),
        selected: widget.selected,
        onSelected: (_) => widget.onSelected(),
        showCheckmark: false,
        visualDensity: VisualDensity.compact,
        side: BorderSide(
          color: widget.selected ? colors.primary : colors.outlineVariant,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DelfosRadius.sm),
        ),
      ),
    );
  }
}
