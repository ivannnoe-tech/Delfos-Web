import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../delfos_states.dart';

class CatalogEntityList extends StatelessWidget {
  const CatalogEntityList({
    required this.children,
    required this.emptyTitle,
    required this.emptyDescription,
    super.key,
  });

  final List<Widget> children;
  final String emptyTitle;
  final String emptyDescription;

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

    return Column(
      children: [
        for (final child in children) ...[
          child,
          if (child != children.last) const SizedBox(height: DelfosSpacing.sm),
        ],
      ],
    );
  }
}
