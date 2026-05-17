import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';

class DelfosSkeletonLine extends StatelessWidget {
  const DelfosSkeletonLine({
    super.key,
    this.width,
    this.height = 12,
    this.lines = 1,
  });

  final double? width;
  final double height;
  final int lines;

  static const _widthFactors = [1.0, 0.80, 0.60, 0.45, 0.55, 0.40];

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context)
        .colorScheme
        .onSurface
        .withValues(alpha: DelfosOpacity.skeleton);

    if (lines <= 1) {
      return _bar(color, width);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: List.generate(lines, (i) {
        final factor = _widthFactors[i % _widthFactors.length];
        return Padding(
          padding: EdgeInsets.only(top: i == 0 ? 0 : DelfosSpacing.xs),
          child: FractionallySizedBox(
            widthFactor: factor,
            child: _bar(color, null),
          ),
        );
      }),
    );
  }

  Widget _bar(Color color, double? overrideWidth) {
    return Container(
      width: overrideWidth,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(DelfosRadius.xs),
      ),
    );
  }
}
