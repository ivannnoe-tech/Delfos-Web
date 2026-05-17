import '../../../../shared/widgets/template/template_domain_chip.dart';
import '../../../../shared/widgets/template/template_readiness_card.dart';
import '../../../../shared/widgets/template/template_status_badge.dart';

/// Deterministic mapping from readiness/domain/status metadata to the set of
/// [TemplateBadgeKind]s an asset should surface.
///
/// Declarative only — no template engine, no side effects.
List<TemplateBadgeKind> templateBadgesFor({
  required TemplateReadinessLevel level,
  required TemplateDomain domain,
  required String status,
  bool requiresMapping = false,
}) {
  final badges = <TemplateBadgeKind>[];

  switch (level) {
    case TemplateReadinessLevel.templatePremium:
    case TemplateReadinessLevel.templateReady:
      badges.add(TemplateBadgeKind.templateReady);
      break;
    case TemplateReadinessLevel.almostReady:
      badges.add(TemplateBadgeKind.draftTemplate);
      break;
    case TemplateReadinessLevel.notRecommended:
      badges.add(TemplateBadgeKind.needsReview);
      break;
  }

  badges.add(TemplateBadgeKind.reusable);

  if (domain != TemplateDomain.undefined) {
    badges.add(TemplateBadgeKind.domainTemplate);
  }

  final blocked = status == 'deprecated' || status == 'archived';
  if (!blocked) {
    badges.add(TemplateBadgeKind.cloneSafe);
  }

  if (requiresMapping) {
    badges.add(TemplateBadgeKind.requiresMapping);
  }

  return badges;
}
