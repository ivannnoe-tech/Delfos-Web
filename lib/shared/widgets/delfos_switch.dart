import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';

class DelfosSwitch extends StatelessWidget {
  const DelfosSwitch({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.enabled = true,
    this.description,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool enabled;
  final String? description;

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
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: enabled
                            ? colors.onSurface
                            : colors.onSurfaceVariant,
                      ),
                    ),
                    if (description != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        description!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: DelfosSpacing.sm),
              _SwitchTrack(value: value, colors: colors),
            ],
          ),
        ),
      ),
    );
  }
}

class _SwitchTrack extends StatelessWidget {
  const _SwitchTrack({required this.value, required this.colors});

  final bool value;
  final ColorScheme colors;

  static const _trackWidth = 36.0;
  static const _trackHeight = 20.0;
  static const _thumbSize = 16.0;
  static const _thumbInset = 2.0;

  @override
  Widget build(BuildContext context) {
    final dark = colors.brightness == Brightness.dark;
    final activeTrack = colors.primary;
    final inactiveTrack =
        dark ? DelfosColors.darkSurfaceMuted : DelfosColors.lightBorder;

    return AnimatedContainer(
      duration: DelfosDurations.fast,
      curve: DelfosCurves.defaultCurve,
      width: _trackWidth,
      height: _trackHeight,
      decoration: BoxDecoration(
        color: value ? activeTrack : inactiveTrack,
        borderRadius: BorderRadius.circular(_trackHeight / 2),
      ),
      child: AnimatedAlign(
        duration: DelfosDurations.fast,
        curve: DelfosCurves.defaultCurve,
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        child: Padding(
          padding: const EdgeInsets.all(_thumbInset),
          child: Container(
            width: _thumbSize,
            height: _thumbSize,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}
