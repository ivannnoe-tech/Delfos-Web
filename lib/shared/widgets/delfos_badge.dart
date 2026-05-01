import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';

class DelfosBadge extends StatelessWidget {
  const DelfosBadge({
    required this.label,
    this.icon,
    super.key,
  });

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Chip(
      avatar: icon == null ? null : Icon(icon, size: 16),
      label: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      visualDensity: VisualDensity.compact,
      backgroundColor: colors.surfaceContainerLow,
      side: BorderSide(color: colors.outlineVariant),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
      ),
    );
  }
}
