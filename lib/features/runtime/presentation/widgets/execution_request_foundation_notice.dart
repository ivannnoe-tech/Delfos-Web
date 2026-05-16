import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';

/// Inline foundation notice — a calm, tonal info banner consistent with the
/// canonical visual reference (`docs/visual-reference/delfos-app.html`): a
/// solid tonal surface, hairline-free coloured block, leading icon and a
/// hierarchical title + body. Reused across the runtime detail sections.
class ExecutionRequestFoundationNotice extends StatelessWidget {
  const ExecutionRequestFoundationNotice({
    this.title = 'Solicitação declarativa',
    this.message =
        'Runtime real será fase futura. Nenhuma query será executada. '
            'Nenhum conector será chamado. Nenhum PDF/Excel/CSV será gerado.',
    this.icon = Icons.shield_outlined,
    super.key,
  });

  final String title;
  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final dark = colors.brightness == Brightness.dark;
    final surface =
        dark ? DelfosColors.infoSurfaceDark : DelfosColors.infoSurface;
    final foreground = dark ? DelfosColors.infoDark : DelfosColors.info;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
      ),
      child: Padding(
        padding: const EdgeInsets.all(DelfosSpacing.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: foreground),
            const SizedBox(width: DelfosSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: DelfosTypography.titleWeight,
                          color: foreground,
                        ),
                  ),
                  const SizedBox(height: DelfosSpacing.xxs),
                  Text(
                    message,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
