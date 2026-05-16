import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';

/// Surface container of the Design System: bordered, rounded surface with an
/// optional title/subtitle header above the body. Visual identity (border,
/// radius, surface) comes from the theme — see `docs/visual-reference/`.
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
              const SizedBox(height: DelfosSpacing.md),
            ],
            child,
          ],
        ),
      ),
    );
  }
}
