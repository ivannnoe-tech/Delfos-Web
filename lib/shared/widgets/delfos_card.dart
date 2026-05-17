import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';

/// Surface container of the Design System: bordered, rounded, flat surface
/// with an optional header (title/subtitle + trailing) separated from the
/// body by a hairline divider. Identity follows the canonical visual
/// reference (`docs/visual-reference/`: `.card`, `.card-head`, `.card-body`).
///
/// Shadow elevates from hairline to elevated on mouse hover.
class DelfosCard extends StatefulWidget {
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
  State<DelfosCard> createState() => _DelfosCardState();
}

class _DelfosCardState extends State<DelfosCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hasHeader = widget.title != null || widget.trailing != null;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: DelfosDurations.fast,
        curve: DelfosCurves.defaultCurve,
        decoration: BoxDecoration(
          boxShadow: _isHovered ? DelfosShadows.elevated : DelfosShadows.hairline,
          borderRadius: BorderRadius.circular(DelfosRadius.md),
        ),
        child: Card(
          clipBehavior: Clip.antiAlias,
          elevation: 0,
          child: Padding(
            padding: const EdgeInsets.all(DelfosSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (hasHeader) ...[
                  Row(
                    children: [
                      if (widget.title != null)
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                widget.title!,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.titleMedium,
                              ),
                              if (widget.subtitle != null) ...[
                                const SizedBox(height: 2),
                                Text(
                                  widget.subtitle!,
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
                      if (widget.trailing != null) ...[
                        const SizedBox(width: DelfosSpacing.sm),
                        widget.trailing!,
                      ],
                    ],
                  ),
                  // Hairline divider between header and body (reference
                  // `.card-head` border). Occupies the same vertical space the
                  // header/body gap used before, so the card height is unchanged.
                  const Divider(height: DelfosSpacing.md),
                ],
                widget.child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
