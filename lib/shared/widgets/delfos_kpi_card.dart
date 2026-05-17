import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';

enum DelfosKpiTrend { up, down, neutral }

class DelfosKpiCard extends StatefulWidget {
  const DelfosKpiCard({
    super.key,
    required this.label,
    required this.value,
    this.description,
    this.icon,
    this.tone,
    this.trend = DelfosKpiTrend.neutral,
    this.trendLabel,
  });

  final String label;
  final String value;
  final String? description;
  final IconData? icon;
  final Color? tone;
  final DelfosKpiTrend trend;
  final String? trendLabel;

  @override
  State<DelfosKpiCard> createState() => _DelfosKpiCardState();
}

class _DelfosKpiCardState extends State<DelfosKpiCard> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = colors.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(DelfosSpacing.md),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(DelfosRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.icon != null) ...[
            _IconChip(
              icon: widget.icon!,
              tone: widget.tone ?? colors.primary,
              colors: colors,
            ),
            const SizedBox(height: DelfosSpacing.sm),
          ],
          Text(
            widget.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: DelfosSpacing.xxs),
          _AnimatedValue(
            value: widget.value,
            style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: DelfosTypography.titleWeight,
                ) ??
                const TextStyle(),
          ),
          if (widget.trend != DelfosKpiTrend.neutral ||
              widget.trendLabel != null) ...[
            const SizedBox(height: DelfosSpacing.xs),
            _TrendRow(
              trend: widget.trend,
              trendLabel: widget.trendLabel,
              dark: dark,
              textTheme: theme.textTheme,
            ),
          ],
          if (widget.description != null) ...[
            const SizedBox(height: DelfosSpacing.xxs),
            Text(
              widget.description!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _IconChip extends StatelessWidget {
  const _IconChip({
    required this.icon,
    required this.tone,
    required this.colors,
  });

  final IconData icon;
  final Color tone;
  final ColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: tone.withValues(alpha: DelfosOpacity.selected),
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
      ),
      child: Icon(icon, color: tone, size: 17),
    );
  }
}

class _AnimatedValue extends StatelessWidget {
  const _AnimatedValue({required this.value, required this.style});

  final String value;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final numeric = double.tryParse(
      value.replaceAll(RegExp(r'[^\d.,\-]'), '').replaceAll(',', '.'),
    );

    if (numeric == null) {
      return Text(
        value,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: style,
      );
    }

    final prefix = value.substring(
      0,
      value.indexOf(RegExp(r'[\d\-]')),
    );
    final suffix = value.replaceAll(RegExp(r'^[^\d]*[\d.,\-]+'), '');

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: numeric),
      duration: const Duration(milliseconds: 400),
      curve: DelfosCurves.defaultCurve,
      builder: (context, animatedValue, _) {
        final formatted = _formatNumber(animatedValue, numeric);
        return Text(
          '$prefix$formatted$suffix',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style,
        );
      },
    );
  }

  String _formatNumber(double animated, double target) {
    if (target == target.roundToDouble() && !value.contains('.')) {
      return animated.round().toString();
    }
    final decimals = value.contains('.')
        ? value.split('.').last.replaceAll(RegExp(r'[^\d]'), '').length
        : 0;
    return animated.toStringAsFixed(decimals.clamp(0, 4));
  }
}

class _TrendRow extends StatelessWidget {
  const _TrendRow({
    required this.trend,
    required this.trendLabel,
    required this.dark,
    required this.textTheme,
  });

  final DelfosKpiTrend trend;
  final String? trendLabel;
  final bool dark;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (trend) {
      DelfosKpiTrend.up => (
          Icons.arrow_upward,
          dark ? DelfosColors.successDark : DelfosColors.success,
        ),
      DelfosKpiTrend.down => (
          Icons.arrow_downward,
          dark ? DelfosColors.dangerDark : DelfosColors.danger,
        ),
      DelfosKpiTrend.neutral => (
          Icons.remove,
          dark ? DelfosColors.darkMutedText : DelfosColors.lightMutedText,
        ),
    };

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: DelfosIconSizes.xs, color: color),
        if (trendLabel != null) ...[
          const SizedBox(width: DelfosSpacing.xxs),
          Flexible(
            child: Text(
              trendLabel!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.labelSmall?.copyWith(color: color),
            ),
          ),
        ],
      ],
    );
  }
}
