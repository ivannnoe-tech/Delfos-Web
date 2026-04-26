import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';

class DelfosResponsiveGrid extends StatelessWidget {
  const DelfosResponsiveGrid({
    required this.children,
    this.minItemWidth = 280,
    this.spacing = DelfosSpacing.md,
    super.key,
  });

  final List<Widget> children;
  final double minItemWidth;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns =
            (constraints.maxWidth / minItemWidth).floor().clamp(1, 4).toInt();

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: spacing,
            mainAxisSpacing: spacing,
            mainAxisExtent: 156,
          ),
          itemCount: children.length,
          itemBuilder: (context, index) => children[index],
        );
      },
    );
  }
}
