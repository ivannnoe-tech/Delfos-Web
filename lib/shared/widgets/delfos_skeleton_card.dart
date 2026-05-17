import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import 'delfos_shimmer.dart';
import 'delfos_skeleton_line.dart';

class DelfosSkeletonCard extends StatelessWidget {
  const DelfosSkeletonCard({super.key});

  @override
  Widget build(BuildContext context) {
    final borderColor = Theme.of(context).colorScheme.brightness == Brightness.dark
        ? DelfosColors.darkBorder
        : DelfosColors.lightBorder;

    final skeletonColor = Theme.of(context)
        .colorScheme
        .onSurface
        .withValues(alpha: DelfosOpacity.skeleton);

    return DelfosShimmer(
      child: Container(
        padding: const EdgeInsets.all(DelfosSpacing.md),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(DelfosRadius.md),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const FractionallySizedBox(
              widthFactor: 0.60,
              child: DelfosSkeletonLine(height: 14),
            ),
            const SizedBox(height: DelfosSpacing.sm),
            const DelfosSkeletonLine(lines: 2),
            const SizedBox(height: DelfosSpacing.sm),
            Row(
              children: [
                _pill(skeletonColor, 48),
                const SizedBox(width: DelfosSpacing.xs),
                _pill(skeletonColor, 36),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _pill(Color color, double width) {
    return Container(
      width: width,
      height: 18,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
      ),
    );
  }
}
