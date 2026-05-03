import 'package:flutter/material.dart';

import '../../../../core/security/sensitive_values.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../domain/execution_request_dry_run.dart';
import 'execution_request_runtime_copy.dart';
import 'execution_request_status_badges.dart';

class ExecutionRequestReadinessOverview extends StatelessWidget {
  const ExecutionRequestReadinessOverview({required this.result, super.key});

  final ExecutionRequestDryRunResult result;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final blockers = result.blockers.length;
    final warnings = result.warnings.length;
    final checks = result.checks.length;
    final ready = result.ready;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
      ),
      child: Padding(
        padding: const EdgeInsets.all(DelfosSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              ready == false
                  ? 'Readiness bloqueada'
                  : 'Readiness declarativa validada',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: DelfosTypography.titleWeight,
                  ),
            ),
            const SizedBox(height: DelfosSpacing.xs),
            Text(
              ready == false
                  ? 'A demo controlada nao deve ser executada enquanto houver blockers declarativos.'
                  : 'A verificacao olhou apenas contratos persistidos. Nao houve chamada a conector ou fonte de cliente.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: DelfosSpacing.sm),
            Wrap(
              spacing: DelfosSpacing.xs,
              runSpacing: DelfosSpacing.xs,
              children: [
                CatalogBadge(
                  label: ready == null
                      ? 'ready nao informado'
                      : ready
                          ? 'ready=true'
                          : 'ready=false',
                  tone: readinessTone(blockers: blockers, warnings: warnings),
                  compact: true,
                ),
                CatalogBadge(
                  label: result.recommendedStatus.isEmpty
                      ? 'status recomendado nao informado'
                      : 'recomendado: ${_safeDisplay(result.recommendedStatus)}',
                  tone: executionRequestStatusTone(result.recommendedStatus),
                  compact: true,
                ),
                CatalogBadge(
                  label: result.mode.isEmpty
                      ? 'mode nao informado'
                      : executionRequestModeLabel(result.mode),
                  tone: executionRequestModeTone(result.mode),
                  compact: true,
                ),
                CatalogBadge(
                  label: '$blockers blocker(s)',
                  tone: blockers > 0
                      ? CatalogBadgeTone.danger
                      : CatalogBadgeTone.success,
                  compact: true,
                ),
                CatalogBadge(
                  label: '$warnings warning(s)',
                  tone: warnings > 0
                      ? CatalogBadgeTone.warning
                      : CatalogBadgeTone.success,
                  compact: true,
                ),
                CatalogBadge(
                  label: '$checks check(s) aprovado(s)',
                  tone: CatalogBadgeTone.success,
                  compact: true,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class ExecutionRequestReadinessItems extends StatelessWidget {
  const ExecutionRequestReadinessItems({
    required this.title,
    required this.emptyLabel,
    required this.items,
    required this.tone,
    required this.icon,
    super.key,
  });

  final String title;
  final String emptyLabel;
  final List<ExecutionRequestReadinessItem> items;
  final CatalogBadgeTone tone;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: colors.primary),
            const SizedBox(width: DelfosSpacing.xs),
            CatalogDetailLabel(label: title),
          ],
        ),
        const SizedBox(height: DelfosSpacing.xxs),
        Text(
          '${items.length} item(ns) declarativo(s).',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
        ),
        const SizedBox(height: DelfosSpacing.xs),
        if (items.isEmpty)
          Text(
            emptyLabel,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
          )
        else
          Column(
            children: [
              for (final item in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: DelfosSpacing.xs),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(color: colors.outlineVariant),
                      borderRadius: BorderRadius.circular(DelfosRadius.sm),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(DelfosSpacing.sm),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CatalogBadge(
                            label: _safeDisplay(item.code),
                            tone: tone,
                            compact: true,
                          ),
                          const SizedBox(height: DelfosSpacing.xs),
                          CatalogDetailRow(
                            label: 'Mensagem',
                            value: _safeDisplay(item.message),
                          ),
                          CatalogDetailRow(
                            label: 'Alvo declarativo',
                            value: _safeOptionalDisplay(item.target),
                            monospace: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

String _safeDisplay(String value) {
  final sanitized = sanitizeDeclarativeText(value);
  return sanitized == sensitiveValuePlaceholder ? '-' : sanitized;
}

String? _safeOptionalDisplay(String? value) {
  final normalized = value?.trim();
  if (normalized == null || normalized.isEmpty) {
    return null;
  }
  return _safeDisplay(normalized);
}
