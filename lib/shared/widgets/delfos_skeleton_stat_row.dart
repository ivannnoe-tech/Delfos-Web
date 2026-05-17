import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import 'delfos_shimmer.dart';
import 'delfos_skeleton_line.dart';

class DelfosSkeletonStatRow extends StatelessWidget {
  const DelfosSkeletonStatRow({super.key, this.count = 3});

  final int count;

  @override
  Widget build(BuildContext context) {
    final borderColor = Theme.of(context).colorScheme.brightness == Brightness.dark
        ? DelfosColors.darkBorder
        : DelfosColors.lightBorder;

    return DelfosShimmer(
      child: Row(
        children: List.generate(count, (i) {
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                right: i < count - 1 ? DelfosSpacing.sm : 0,
              ),
              child: Container(
                padding: const EdgeInsets.all(DelfosSpacing.md),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(DelfosRadius.md),
                  border: Border.all(color: borderColor),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FractionallySizedBox(
                      widthFactor: 0.50,
                      child: DelfosSkeletonLine(height: 12),
                    ),
                    SizedBox(height: DelfosSpacing.xs),
                    FractionallySizedBox(
                      widthFactor: 0.30,
                      child: DelfosSkeletonLine(height: 20),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
