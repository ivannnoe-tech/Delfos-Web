import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';

class DelfosCard extends StatelessWidget {
  const DelfosCard({
    required this.child,
    this.title,
    this.trailing,
    super.key,
  });

  final String? title;
  final Widget? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(DelfosSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null || trailing != null) ...[
              Row(
                children: [
                  if (title != null)
                    Expanded(
                      child: Text(
                        title!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium,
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
