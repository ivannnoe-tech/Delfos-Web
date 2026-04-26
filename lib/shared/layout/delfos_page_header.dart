import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';

class DelfosPageHeader extends StatelessWidget {
  const DelfosPageHeader({
    required this.title,
    this.description,
    this.actions,
    super.key,
  });

  final String title;
  final String? description;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      runSpacing: DelfosSpacing.md,
      spacing: DelfosSpacing.lg,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (description != null) ...[
                const SizedBox(height: DelfosSpacing.xs),
                Text(
                  description!,
                  style: textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (actions case final actions? when actions.isNotEmpty)
          Wrap(
            spacing: DelfosSpacing.sm,
            runSpacing: DelfosSpacing.sm,
            children: actions,
          ),
      ],
    );
  }
}
