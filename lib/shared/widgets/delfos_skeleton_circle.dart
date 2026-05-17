import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';

class DelfosSkeletonCircle extends StatelessWidget {
  const DelfosSkeletonCircle({super.key, this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context)
        .colorScheme
        .onSurface
        .withValues(alpha: DelfosOpacity.skeleton);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}
