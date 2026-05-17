import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import 'delfos_shimmer.dart';

class DelfosSkeletonTable extends StatelessWidget {
  const DelfosSkeletonTable({super.key, this.rows = 5, this.columns = 3});

  final int rows;
  final int columns;

  @override
  Widget build(BuildContext context) {
    final dividerColor = Theme.of(context).dividerColor;

    return DelfosShimmer(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _row(context, isHeader: true),
          Divider(height: 1, color: dividerColor),
          for (int i = 0; i < rows; i++) ...[
            _row(context, isHeader: false),
            if (i < rows - 1) Divider(height: 1, color: dividerColor),
          ],
        ],
      ),
    );
  }

  Widget _row(BuildContext context, {required bool isHeader}) {
    final opacity = isHeader
        ? DelfosOpacity.skeleton + 0.04
        : DelfosOpacity.skeleton;
    final color = Theme.of(context)
        .colorScheme
        .onSurface
        .withValues(alpha: opacity);
    final height = isHeader ? 14.0 : 12.0;

    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: DelfosSpacing.sm,
        horizontal: DelfosSpacing.md,
      ),
      child: Row(
        children: List.generate(columns, (col) {
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                right: col < columns - 1 ? DelfosSpacing.md : 0,
              ),
              child: Container(
                height: height,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(DelfosRadius.xs),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
