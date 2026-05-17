import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';

class DelfosCheckbox extends StatelessWidget {
  const DelfosCheckbox({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Opacity(
      opacity: enabled ? 1.0 : DelfosOpacity.disabled,
      child: GestureDetector(
        onTap: enabled ? () => onChanged(!value) : null,
        child: MouseRegion(
          cursor: enabled
              ? SystemMouseCursors.click
              : SystemMouseCursors.basic,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _CheckboxBox(
                value: value,
                enabled: enabled,
                colors: colors,
              ),
              const SizedBox(width: DelfosSpacing.xs),
              Flexible(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: enabled
                        ? colors.onSurface
                        : colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CheckboxBox extends StatelessWidget {
  const _CheckboxBox({
    required this.value,
    required this.enabled,
    required this.colors,
  });

  final bool value;
  final bool enabled;
  final ColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: DelfosDurations.micro,
      curve: DelfosCurves.defaultCurve,
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        color: value ? colors.primary : Colors.transparent,
        border: Border.all(
          color: value ? colors.primary : colors.outline,
          width: 1.5,
        ),
        borderRadius: BorderRadius.circular(DelfosRadius.xs),
      ),
      child: value
          ? const Icon(
              Icons.check,
              size: 14,
              color: Colors.white,
            )
          : null,
    );
  }
}
