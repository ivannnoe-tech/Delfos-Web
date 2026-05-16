import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';

/// Surface container of the Design System: bordered, rounded, flat surface
/// with an optional header (title/subtitle + trailing) separated from the
/// body by a hairline divider. Identity follows the canonical visual
/// reference (`docs/visual-reference/`: `.card`, `.card-head`, `.card-body`).
class DelfosCard extends StatelessWidget {
  const DelfosCard({
    required this.child,
    this.title,
    this.subtitle,
    this.trailing,
    super.key,
  });

  final String? title;
  final String? subtitle;
  final Widget? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hasHeader = title != null || trailing != null;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(DelfosSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (hasHeader) ...[
              Row(
                children: [
                  if (title != null)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            title!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleMedium,
                          ),
                          if (subtitle != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              subtitle!,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodySmall?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  if (trailing != null) ...[
                    const SizedBox(width: DelfosSpacing.sm),
                    trailing!,
                  ],
                ],
              ),
              // Hairline divider between header and body (reference
              // `.card-head` border). Occupies the same vertical space the
              // header/body gap used before, so the card height is unchanged.
              const Divider(height: DelfosSpacing.md),
            ],
            child,
          ],
        ),
      ),
    );
  }
}
