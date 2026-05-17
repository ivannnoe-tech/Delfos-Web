import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../delfos_shimmer.dart';
import '../delfos_skeleton_line.dart';

/// Premium loading skeleton that mirrors the catalog entity list layout.
///
/// Renders a shimmering column of card-shaped placeholders so the loading
/// state previews the real layout instead of an isolated spinner.
class CatalogListSkeleton extends StatelessWidget {
  const CatalogListSkeleton({this.rows = 5, super.key});

  final int rows;

  @override
  Widget build(BuildContext context) {
    return DelfosShimmer(
      child: Column(
        children: [
          for (var i = 0; i < rows; i++) ...[
            const _SkeletonRow(),
            if (i < rows - 1) const SizedBox(height: DelfosSpacing.sm),
          ],
        ],
      ),
    );
  }
}

class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final block =
        dark ? DelfosColors.darkSurfaceMuted : DelfosColors.lightSurfaceMuted;

    return Container(
      padding: const EdgeInsets.all(DelfosSpacing.md),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(DelfosRadius.md),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: block,
              borderRadius: BorderRadius.circular(DelfosRadius.sm),
            ),
          ),
          const SizedBox(width: DelfosSpacing.md),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DelfosSkeletonLine(width: 220, height: 14),
                SizedBox(height: DelfosSpacing.xs),
                DelfosSkeletonLine(width: 140, height: 10),
                SizedBox(height: DelfosSpacing.sm),
                DelfosSkeletonLine(width: double.infinity, height: 10),
              ],
            ),
          ),
          const SizedBox(width: DelfosSpacing.md),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                width: 64,
                height: 22,
                decoration: BoxDecoration(
                  color: block,
                  borderRadius: BorderRadius.circular(DelfosRadius.sm),
                ),
              ),
              const SizedBox(height: DelfosSpacing.xs),
              const DelfosSkeletonLine(width: 90, height: 10),
            ],
          ),
        ],
      ),
    );
  }
}
