import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';

/// Informational hint describing safe duplication of an asset.
///
/// This widget is purely declarative: it explains what a future safe
/// duplication would and would not copy. It performs NO duplication, has no
/// action callback and triggers no template engine.
class SafeDuplicateHint extends StatelessWidget {
  const SafeDuplicateHint({
    this.includes = const [],
    this.excludes = const [],
    this.dependencies = const [],
    this.warnings = const [],
    super.key,
  });

  /// What a safe duplication would carry over (declarative structure).
  final List<String> includes;

  /// What would NOT be duplicated (ids, ownership, runtime, secrets).
  final List<String> excludes;

  /// Dependencies the duplicated asset would still rely on.
  final List<String> dependencies;

  /// Conditions that require attention before reuse.
  final List<String> warnings;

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
    final accent = dark ? DelfosColors.infoDark : DelfosColors.info;
    final okColor = dark ? DelfosColors.successDark : DelfosColors.success;
    final warnColor = dark ? DelfosColors.warningDark : DelfosColors.warning;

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
                Icons.copy_all_outlined,
                size: DelfosIconSizes.md,
                color: accent,
              ),
              const SizedBox(width: DelfosSpacing.xs),
              Expanded(
                child: Text(
                  'Duplicação segura',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: DelfosSpacing.xs),
          Text(
            'Este ativo poderá servir de base para novos ativos. A duplicação '
            'segura real será habilitada em fase futura.',
            style: TextStyle(
              color: mutedColor,
              fontSize: 12,
              fontStyle: FontStyle.italic,
            ),
          ),
          if (includes.isNotEmpty)
            _block(
              label: 'Seria duplicado',
              items: includes,
              icon: Icons.check_circle_outline,
              color: okColor,
              textColor: textColor,
            ),
          if (excludes.isNotEmpty)
            _block(
              label: 'Não seria duplicado',
              items: excludes,
              icon: Icons.do_not_disturb_on_outlined,
              color: mutedColor,
              textColor: textColor,
            ),
          if (dependencies.isNotEmpty)
            _block(
              label: 'Dependências mantidas',
              items: dependencies,
              icon: Icons.link_outlined,
              color: accent,
              textColor: textColor,
            ),
          if (warnings.isNotEmpty)
            _block(
              label: 'Atenção antes de reutilizar',
              items: warnings,
              icon: Icons.warning_amber_outlined,
              color: warnColor,
              textColor: textColor,
            ),
        ],
      ),
    );
  }

  Widget _block({
    required String label,
    required List<String> items,
    required IconData icon,
    required Color color,
    required Color textColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: DelfosSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label.toUpperCase(),
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 4),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, size: DelfosIconSizes.xs, color: color),
                  const SizedBox(width: DelfosSpacing.xxs),
                  Expanded(
                    child: Text(
                      item,
                      style: TextStyle(color: textColor, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
