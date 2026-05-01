import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../delfos_states.dart';

class CatalogEntityList extends StatelessWidget {
  const CatalogEntityList({
    required this.children,
    required this.emptyTitle,
    required this.emptyDescription,
    this.maxColumns = 1,
    this.minCardWidth = 520,
    super.key,
  });

  final List<Widget> children;
  final String emptyTitle;
  final String emptyDescription;
  final int maxColumns;
  final double minCardWidth;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) {
      return SizedBox(
        height: 320,
        child: DelfosEmptyState(
          title: emptyTitle,
          description: emptyDescription,
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = _columnCount(constraints.maxWidth);

        if (columns == 1) {
          return Column(
            children: [
              for (final child in children) ...[
                child,
                if (child != children.last)
                  const SizedBox(height: DelfosSpacing.sm),
              ],
            ],
          );
        }

        final cardWidth =
            (constraints.maxWidth - (DelfosSpacing.sm * (columns - 1))) /
                columns;

        return Wrap(
          spacing: DelfosSpacing.sm,
          runSpacing: DelfosSpacing.sm,
          children: [
            for (final child in children)
              SizedBox(
                width: cardWidth,
                child: child,
              ),
          ],
        );
      },
    );
  }

  int _columnCount(double width) {
    if (maxColumns <= 1 || width < minCardWidth * 2) {
      return 1;
    }

    final byWidth = (width / minCardWidth).floor();
    return byWidth.clamp(1, maxColumns).toInt();
  }
}
