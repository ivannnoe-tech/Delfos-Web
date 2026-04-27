import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_badge.dart';

class CatalogTags extends StatelessWidget {
  const CatalogTags({
    required this.tags,
    super.key,
  });

  final List<String> tags;

  @override
  Widget build(BuildContext context) {
    if (tags.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: DelfosSpacing.sm),
      child: Wrap(
        spacing: DelfosSpacing.xs,
        runSpacing: DelfosSpacing.xs,
        children: [
          for (final tag in tags) DelfosBadge(label: tag),
        ],
      ),
    );
  }
}
