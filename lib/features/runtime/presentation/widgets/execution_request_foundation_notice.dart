import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';

class ExecutionRequestFoundationNotice extends StatelessWidget {
  const ExecutionRequestFoundationNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.primaryContainer.withValues(alpha: 0.32),
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(DelfosSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Solicitação declarativa',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: DelfosTypography.titleWeight,
                  ),
            ),
            const SizedBox(height: DelfosSpacing.xs),
            Text(
              'Runtime real será fase futura. Nenhuma query será executada. Nenhum conector será chamado. Nenhum PDF/Excel/CSV será gerado.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
