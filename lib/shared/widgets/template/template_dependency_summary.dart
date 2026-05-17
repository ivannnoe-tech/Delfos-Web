import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';

/// Category of a dependency required for template reuse.
enum TemplateDependencyKind {
  dataset,
  query,
  dashboard,
  report,
  fieldMapping,
  variable,
}

/// A single dependency an asset needs to be reused as a template.
class TemplateDependency {
  const TemplateDependency({
    required this.kind,
    required this.label,
    this.value,
    this.satisfied = true,
  });

  final TemplateDependencyKind kind;
  final String label;
  final String? value;

  /// Whether the dependency is currently resolvable/declared.
  final bool satisfied;
}

/// Summarises what an asset depends on before it can be reused as a template.
///
/// Declarative metadata view only — no lineage engine, no runtime resolution.
class TemplateDependencySummary extends StatelessWidget {
  const TemplateDependencySummary({
    required this.dependencies,
    this.warnings = const [],
    super.key,
  });

  final List<TemplateDependency> dependencies;
  final List<String> warnings;

  static IconData _kindIcon(TemplateDependencyKind kind) => switch (kind) {
        TemplateDependencyKind.dataset => Icons.storage_outlined,
        TemplateDependencyKind.query => Icons.query_stats_outlined,
        TemplateDependencyKind.dashboard => Icons.dashboard_outlined,
        TemplateDependencyKind.report => Icons.description_outlined,
        TemplateDependencyKind.fieldMapping => Icons.swap_horiz_outlined,
        TemplateDependencyKind.variable => Icons.tune_outlined,
      };

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final dark = brightness == Brightness.dark;
    final surfaceColor =
        dark ? DelfosColors.darkSurface : DelfosColors.lightSurface;
    final mutedSurface =
        dark ? DelfosColors.darkSurfaceMuted : DelfosColors.lightSurfaceMuted;
    final borderColor =
        dark ? DelfosColors.darkBorder : DelfosColors.lightBorder;
    final mutedColor =
        dark ? DelfosColors.darkMutedText : DelfosColors.lightMutedText;
    final textColor = dark ? DelfosColors.darkText : DelfosColors.lightText;
    final accent = dark ? DelfosColors.infoDark : DelfosColors.info;
    final okColor = dark ? DelfosColors.successDark : DelfosColors.success;
    final warnColor = dark ? DelfosColors.warningDark : DelfosColors.warning;
    final satisfied = dependencies.where((d) => d.satisfied).length;

    return Container(
      padding: const EdgeInsets.all(DelfosSpacing.md),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(DelfosRadius.lg),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(
                Icons.account_tree_outlined,
                size: DelfosIconSizes.md,
                color: accent,
              ),
              const SizedBox(width: DelfosSpacing.xs),
              Expanded(
                child: Text(
                  'Dependências para reutilização',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '$satisfied/${dependencies.length}',
                style: TextStyle(
                  color: mutedColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: DelfosSpacing.sm),
          if (dependencies.isEmpty)
            Text(
              'Nenhuma dependência declarada.',
              style: TextStyle(
                color: mutedColor,
                fontSize: 12,
                fontStyle: FontStyle.italic,
              ),
            )
          else
            for (final dep in dependencies)
              Padding(
                padding: const EdgeInsets.only(bottom: DelfosSpacing.xxs),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: mutedSurface,
                        borderRadius: BorderRadius.circular(DelfosRadius.sm),
                      ),
                      child: Icon(
                        _kindIcon(dep.kind),
                        size: DelfosIconSizes.xs,
                        color: mutedColor,
                      ),
                    ),
                    const SizedBox(width: DelfosSpacing.xs),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            dep.label,
                            style: TextStyle(
                              color: textColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (dep.value != null)
                            Text(
                              dep.value!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: mutedColor,
                                fontSize: 11,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Icon(
                      dep.satisfied
                          ? Icons.check_circle_outline
                          : Icons.error_outline,
                      size: DelfosIconSizes.sm,
                      color: dep.satisfied ? okColor : warnColor,
                    ),
                  ],
                ),
              ),
          if (warnings.isNotEmpty) ...[
            const SizedBox(height: DelfosSpacing.sm),
            for (final warning in warnings)
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.warning_amber_outlined,
                      size: DelfosIconSizes.xs,
                      color: warnColor,
                    ),
                    const SizedBox(width: DelfosSpacing.xxs),
                    Expanded(
                      child: Text(
                        warning,
                        style: TextStyle(color: warnColor, fontSize: 11),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}
