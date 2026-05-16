import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../delfos_icon_button.dart';
import 'catalog_models.dart';

class CatalogDetailPanel extends StatelessWidget {
  const CatalogDetailPanel({
    required this.title,
    required this.subtitle,
    required this.sections,
    this.badges = const [],
    this.onClose,
    super.key,
  });

  final String title;
  final String subtitle;
  final List<Widget> badges;
  final List<CatalogDetailSection> sections;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final padding = MediaQuery.sizeOf(context).width < DelfosBreakpoints.mobile
        ? DelfosSpacing.sm
        : DelfosSpacing.lg;

    // Flat bordered surface (reference `.card`) — no resting shadow, so the
    // panel reads as clean/premium instead of a heavy box.
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(DelfosRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(padding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  fontWeight: DelfosTypography.titleWeight,
                                ),
                          ),
                          const SizedBox(height: DelfosSpacing.xxs),
                          SelectableText(
                            subtitle,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    if (onClose != null)
                      DelfosIconButton(
                        icon: Icons.close,
                        onPressed: onClose,
                        tooltip: 'Fechar detalhes',
                      ),
                  ],
                ),
                if (badges.isNotEmpty) ...[
                  const SizedBox(height: DelfosSpacing.md),
                  Wrap(
                    spacing: DelfosSpacing.xs,
                    runSpacing: DelfosSpacing.xs,
                    children: badges,
                  ),
                ],
              ],
            ),
          ),
          Divider(height: 1, color: colors.outlineVariant),
          for (final section in sections) ...[
            _DetailSectionView(section: section, padding: padding),
            if (section != sections.last)
              Divider(height: 1, color: colors.outlineVariant),
          ],
        ],
      ),
    );
  }
}

class _DetailSectionView extends StatelessWidget {
  const _DetailSectionView({
    required this.section,
    required this.padding,
  });

  final CatalogDetailSection section;
  final double padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            section.title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: DelfosTypography.titleWeight,
                ),
          ),
          const SizedBox(height: DelfosSpacing.sm),
          ...section.children,
        ],
      ),
    );
  }
}
