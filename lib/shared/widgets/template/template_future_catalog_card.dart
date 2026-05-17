import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import 'template_domain_chip.dart';

/// Future-ready preview card for the upcoming template catalog.
///
/// Purely declarative: it advertises that governed assets will become
/// reusable templates organised by domain. No marketplace, no backend, no
/// real catalog behind it.
class TemplateFutureCatalogCard extends StatelessWidget {
  const TemplateFutureCatalogCard({
    this.previewDomains = const [
      TemplateDomain.executivo,
      TemplateDomain.vendas,
      TemplateDomain.financeiro,
      TemplateDomain.operacional,
      TemplateDomain.estoque,
      TemplateDomain.clientes,
    ],
    super.key,
  });

  final List<TemplateDomain> previewDomains;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final dark = brightness == Brightness.dark;
    final surfaceColor =
        dark ? DelfosColors.darkSurface : DelfosColors.lightSurface;
    final borderColor =
        dark ? DelfosColors.darkBorder : DelfosColors.lightBorder;
    final mutedColor =
        dark ? DelfosColors.darkMutedText : DelfosColors.lightMutedText;
    final textColor = dark ? DelfosColors.darkText : DelfosColors.lightText;
    final accent = dark ? DelfosColors.purpleDark : DelfosColors.purple;
    final accentSurface =
        dark ? DelfosColors.purpleSurfaceDark : DelfosColors.purpleSurface;

    return Container(
      padding: const EdgeInsets.all(DelfosSpacing.lg),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(DelfosRadius.xl),
        border: Border.all(color: borderColor),
        boxShadow: DelfosShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(DelfosSpacing.xs),
                decoration: BoxDecoration(
                  color: accentSurface,
                  borderRadius: BorderRadius.circular(DelfosRadius.md),
                ),
                child: Icon(
                  Icons.auto_awesome_mosaic_outlined,
                  size: DelfosIconSizes.md,
                  color: accent,
                ),
              ),
              const SizedBox(width: DelfosSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Catálogo de templates',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Em breve',
                      style: TextStyle(
                        color: accent,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: DelfosSpacing.sm),
          Text(
            'Dashboards, queries e relatórios governados poderão virar '
            'templates reutilizáveis, organizados por domínio de negócio.',
            style: TextStyle(color: mutedColor, fontSize: 13, height: 1.45),
          ),
          const SizedBox(height: DelfosSpacing.md),
          Text(
            'DOMÍNIOS PREVISTOS',
            style: TextStyle(
              color: mutedColor,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: DelfosSpacing.xs),
          Wrap(
            spacing: DelfosSpacing.xs,
            runSpacing: DelfosSpacing.xs,
            children: [
              for (final domain in previewDomains)
                TemplateDomainChip(domain: domain, compact: true),
            ],
          ),
          const SizedBox(height: DelfosSpacing.md),
          Row(
            children: [
              Icon(
                Icons.shield_outlined,
                size: DelfosIconSizes.xs,
                color: mutedColor,
              ),
              const SizedBox(width: DelfosSpacing.xxs),
              Expanded(
                child: Text(
                  'Os templates serão derivados apenas de ativos governados. '
                  'Marketplace e geração automática são fases futuras.',
                  style: TextStyle(
                    color: mutedColor,
                    fontSize: 11,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
