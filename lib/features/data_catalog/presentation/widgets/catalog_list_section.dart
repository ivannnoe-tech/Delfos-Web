import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_states.dart';

class CatalogListSection<T> extends StatelessWidget {
  const CatalogListSection({
    required this.items,
    required this.emptyTitle,
    required this.emptyDescription,
    required this.itemBuilder,
    super.key,
  });

  final List<T> items;
  final String emptyTitle;
  final String emptyDescription;
  final Widget Function(BuildContext context, T item) itemBuilder;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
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
        for (final item in items) ...[
          itemBuilder(context, item),
          const SizedBox(height: DelfosSpacing.md),
        ],
      ],
    );
  }
}
