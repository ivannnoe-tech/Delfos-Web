import 'package:flutter/material.dart';

import '../../../../core/security/sensitive_values.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../domain/execution_request_event.dart';
import 'execution_request_runtime_copy.dart';
import 'execution_request_status_badges.dart';

class ExecutionRequestTimelineItem extends StatelessWidget {
  const ExecutionRequestTimelineItem({
    required this.event,
    required this.isLast,
    super.key,
  });

  final ExecutionRequestEvent event;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: DelfosSpacing.xs),
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: _eventColor(context, event.eventType),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _eventIcon(event.eventType),
              color: colors.onPrimary,
              size: 14,
            ),
          ),
        ),
        const SizedBox(width: DelfosSpacing.sm),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : DelfosSpacing.md),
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
                    _EventBadges(event: event),
                    const SizedBox(height: DelfosSpacing.xs),
                    CatalogDetailRow(
                      label: 'Evento',
                      value: _safeDisplay(event.eventType),
                    ),
                    CatalogDetailRow(
                      label: 'Criado em',
                      value: event.createdAt,
                    ),
                    CatalogDetailRow(
                      label: 'Actor',
                      value: _safeOptionalDisplay(event.actorId),
                      monospace: true,
                    ),
                    CatalogDetailRow(
                      label: 'Role',
                      value: _safeOptionalDisplay(event.actorRole),
                    ),
                    CatalogDetailRow(
                      label: 'Status anterior',
                      value: _safeOptionalDisplay(event.previousStatus),
                    ),
                    CatalogDetailRow(
                      label: 'Novo status',
                      value: _safeOptionalDisplay(event.nextStatus),
                    ),
                    CatalogDetailRow(
                      label: 'Message',
                      value: _safeOptionalDisplay(event.message),
                    ),
                    CatalogDetailRow(
                      label: 'Reason',
                      value: executionRequestReasonLabel(event.reason),
                    ),
                    const SizedBox(height: DelfosSpacing.xs),
                    CatalogDetailLabel(label: 'Metadata sanitizada'),
                    const SizedBox(height: DelfosSpacing.xxs),
                    CatalogMetadataBlock(
                      values: sanitizeDeclarativeMetadata(event.metadata),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _EventBadges extends StatelessWidget {
  const _EventBadges({required this.event});

  final ExecutionRequestEvent event;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: DelfosSpacing.xs,
      runSpacing: DelfosSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        CatalogBadge(
          label:
              '${executionRequestEventLabel(event.eventType)} (${_safeDisplay(event.eventType)})',
          tone: _eventTone(event.eventType),
          compact: true,
        ),
        if (event.reason == 'dry_run_readiness_checked')
          const CatalogBadge(
            label: 'dry_run',
            tone: CatalogBadgeTone.info,
            compact: true,
          ),
        if (event.previousStatus != null || event.nextStatus != null)
          CatalogBadge(
            label:
                '${_safeOptionalDisplay(event.previousStatus) ?? '-'} -> ${_safeOptionalDisplay(event.nextStatus) ?? '-'}',
            tone: executionRequestStatusTone(event.nextStatus ?? ''),
            compact: true,
          ),
      ],
    );
  }
}

CatalogBadgeTone _eventTone(String eventType) {
  return switch (eventType) {
    'accepted' || 'completed_demo' => CatalogBadgeTone.success,
    'blocked' || 'not_supported' => CatalogBadgeTone.warning,
    'failed' => CatalogBadgeTone.danger,
    'status_changed' => CatalogBadgeTone.info,
    _ => CatalogBadgeTone.neutral,
  };
}

Color _eventColor(BuildContext context, String eventType) {
  final colors = Theme.of(context).colorScheme;
  return switch (_eventTone(eventType)) {
    CatalogBadgeTone.success => DelfosColors.success,
    CatalogBadgeTone.warning => DelfosColors.warning,
    CatalogBadgeTone.danger => colors.error,
    CatalogBadgeTone.info => colors.primary,
    _ => colors.outline,
  };
}

IconData _eventIcon(String eventType) {
  return switch (eventType) {
    'accepted' => Icons.check_outlined,
    'blocked' || 'not_supported' => Icons.warning_amber_outlined,
    'failed' => Icons.error_outline,
    'completed_demo' => Icons.task_alt_outlined,
    'status_changed' => Icons.swap_horiz_outlined,
    'note_added' => Icons.notes_outlined,
    _ => Icons.info_outline,
  };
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
