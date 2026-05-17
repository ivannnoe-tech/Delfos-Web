import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';

/// Discrete template-related states an asset can surface.
///
/// Declarative only — these badges describe reuse potential, they do not
/// trigger any template engine, cloning or marketplace behaviour.
enum TemplateBadgeKind {
  templateReady,
  reusable,
  needsReview,
  draftTemplate,
  certifiedTemplate,
  domainTemplate,
  futureTemplate,
  cloneSafe,
  requiresMapping,
}

class _BadgeMapping {
  const _BadgeMapping({
    required this.label,
    required this.tone,
    required this.icon,
    required this.tooltip,
  });

  final String label;
  final String tone;
  final IconData icon;
  final String tooltip;
}

const _badgeMap = <TemplateBadgeKind, _BadgeMapping>{
  TemplateBadgeKind.templateReady: _BadgeMapping(
    label: 'Pronto para template',
    tone: 'success',
    icon: Icons.dashboard_customize_outlined,
    tooltip: 'Este ativo reúne os critérios para virar um modelo reutilizável.',
  ),
  TemplateBadgeKind.reusable: _BadgeMapping(
    label: 'Reutilizável',
    tone: 'info',
    icon: Icons.cached_outlined,
    tooltip:
        'Estrutura declarativa que pode ser reaproveitada em novos ativos.',
  ),
  TemplateBadgeKind.needsReview: _BadgeMapping(
    label: 'Precisa de revisão',
    tone: 'warning',
    icon: Icons.rate_review_outlined,
    tooltip: 'Revise governança e metadados antes de transformar em template.',
  ),
  TemplateBadgeKind.draftTemplate: _BadgeMapping(
    label: 'Rascunho de template',
    tone: 'neutral',
    icon: Icons.edit_note_outlined,
    tooltip: 'Candidato a template ainda em rascunho.',
  ),
  TemplateBadgeKind.certifiedTemplate: _BadgeMapping(
    label: 'Template certificado',
    tone: 'purple',
    icon: Icons.workspace_premium_outlined,
    tooltip: 'Ativo certificado — base confiável para reutilização.',
  ),
  TemplateBadgeKind.domainTemplate: _BadgeMapping(
    label: 'Template de domínio',
    tone: 'primary',
    icon: Icons.category_outlined,
    tooltip: 'Atende a um domínio de negócio identificável.',
  ),
  TemplateBadgeKind.futureTemplate: _BadgeMapping(
    label: 'Template futuro',
    tone: 'neutral',
    icon: Icons.upcoming_outlined,
    tooltip: 'Catálogo de templates será habilitado em fase futura.',
  ),
  TemplateBadgeKind.cloneSafe: _BadgeMapping(
    label: 'Clonagem segura',
    tone: 'success',
    icon: Icons.copy_all_outlined,
    tooltip: 'Pode ser usado como base declarativa para novos ativos.',
  ),
  TemplateBadgeKind.requiresMapping: _BadgeMapping(
    label: 'Requer mapeamento',
    tone: 'warning',
    icon: Icons.link_off_outlined,
    tooltip: 'Reutilização exige revisar datasets ou field mappings.',
  ),
};

/// Tonal pill badge describing a template-related state of an asset.
class TemplateStatusBadge extends StatelessWidget {
  const TemplateStatusBadge({
    required this.kind,
    this.compact = false,
    this.showTooltip = true,
    super.key,
  });

  final TemplateBadgeKind kind;
  final bool compact;
  final bool showTooltip;

  static String labelFor(TemplateBadgeKind kind) => _badgeMap[kind]!.label;

  static Color _foreground(String tone, Brightness brightness) {
    final dark = brightness == Brightness.dark;
    return switch (tone) {
      'primary' => dark ? DelfosColors.primaryDark : DelfosColors.primary,
      'success' => dark ? DelfosColors.successDark : DelfosColors.success,
      'warning' => dark ? DelfosColors.warningDark : DelfosColors.warning,
      'danger' => dark ? DelfosColors.dangerDark : DelfosColors.danger,
      'info' => dark ? DelfosColors.infoDark : DelfosColors.info,
      'purple' => dark ? DelfosColors.purpleDark : DelfosColors.purple,
      _ => dark ? DelfosColors.darkMutedText : DelfosColors.lightMutedText,
    };
  }

  static Color _background(String tone, Brightness brightness) {
    final dark = brightness == Brightness.dark;
    return switch (tone) {
      'primary' => dark ? DelfosColors.primary50Dark : DelfosColors.primary50,
      'success' =>
        dark ? DelfosColors.successSurfaceDark : DelfosColors.successSurface,
      'warning' =>
        dark ? DelfosColors.warningSurfaceDark : DelfosColors.warningSurface,
      'danger' =>
        dark ? DelfosColors.dangerSurfaceDark : DelfosColors.dangerSurface,
      'info' => dark ? DelfosColors.infoSurfaceDark : DelfosColors.infoSurface,
      'purple' =>
        dark ? DelfosColors.purpleSurfaceDark : DelfosColors.purpleSurface,
      _ =>
        dark ? DelfosColors.darkSurfaceMuted : DelfosColors.lightSurfaceMuted,
    };
  }

  @override
  Widget build(BuildContext context) {
    final mapping = _badgeMap[kind]!;
    final brightness = Theme.of(context).brightness;
    final fg = _foreground(mapping.tone, brightness);
    final bg = _background(mapping.tone, brightness);

    final badge = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 190),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? DelfosSpacing.xs : DelfosSpacing.sm,
          vertical: 4,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(DelfosRadius.sm),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(mapping.icon, size: DelfosIconSizes.xs, color: fg),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                mapping.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: fg,
                  fontSize: compact ? 11 : 12,
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (!showTooltip) return badge;
    return Tooltip(message: mapping.tooltip, child: badge);
  }
}
