import 'package:flutter/material.dart';

import '../../../../core/security/sensitive_values.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../domain/execution_request_event.dart';
import 'execution_request_runtime_copy.dart';
import 'execution_request_status_badges.dart';

/// Single timeline event rendered as a clean stepper row, aligned to the
/// canonical visual reference `.rt-event` (`docs/visual-reference/`
/// `data-page="runtime"` `.rt-timeline`): a tonal ring marker connected by a
/// hairline line, a head with a mono event-type chip and timestamp, a message
/// line, an actor/role `by` line and meta-chips for the status transition.
///
/// All event content passes through declarative sanitization — secrets,
/// tokens, admin keys and connection strings are never rendered.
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
    final tone = _eventTone(event.eventType);
    final markerColor = _toneColor(context, tone);

    return Stack(
      children: [
        // Connecting hairline (reference `.rt-event::before`). A bottom-anchored
        // [Positioned] stretches without intrinsic-dimension computation, which
        // keeps the timeline compatible with the LayoutBuilder-based detail
        // rows nested below.
        if (!isLast)
          Positioned(
            left: 7,
            top: 20,
            bottom: 0,
            child: Container(width: 2, color: colors.outlineVariant),
          ),
        Padding(
          padding: EdgeInsets.only(bottom: isLast ? 0 : DelfosSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _TimelineMarker(color: markerColor),
              const SizedBox(width: DelfosSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _EventHead(event: event),
                    if (_message != null) ...[
                      const SizedBox(height: DelfosSpacing.xs),
                      Text(
                        _message!,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                    if (_by != null) ...[
                      const SizedBox(height: DelfosSpacing.xxs),
                      Text(
                        _by!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                      ),
                    ],
                    _MetaChips(event: event),
                    if (event.metadata.isNotEmpty) ...[
                      const SizedBox(height: DelfosSpacing.xs),
                      _MetadataBlock(event: event),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String? get _message {
    final value = event.message?.trim();
    if (value == null || value.isEmpty) {
      return null;
    }
    final sanitized = sanitizeDeclarativeText(value);
    return sanitized == sensitiveValuePlaceholder ? null : sanitized;
  }

  String? get _by {
    final actor = _safeOptionalDisplay(event.actorId);
    final role = _safeOptionalDisplay(event.actorRole);
    final parts = [
      if (actor != null) actor,
      if (role != null) role,
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }
}

/// Tonal ring marker of a timeline event (reference `.rt-dot`). The connecting
/// hairline is drawn separately by [ExecutionRequestTimelineItem].
class _TimelineMarker extends StatelessWidget {
  const _TimelineMarker({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Container(
        width: 16,
        height: 16,
        decoration: BoxDecoration(
          color: colors.surface,
          shape: BoxShape.circle,
          border: Border.all(color: color, width: 3),
        ),
      ),
    );
  }
}

/// Event head: mono event-type chip, timestamp and status badges (reference
/// `.rt-event .head`).
class _EventHead extends StatelessWidget {
  const _EventHead({required this.event});

  final ExecutionRequestEvent event;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Wrap(
      spacing: DelfosSpacing.xs,
      runSpacing: DelfosSpacing.xxs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _EventTypeChip(label: _safeDisplay(event.eventType)),
        Text(
          event.createdAt,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
                fontFamily: 'monospace',
              ),
        ),
        CatalogBadge(
          label: executionRequestEventLabel(event.eventType),
          tone: _eventTone(event.eventType),
          compact: true,
        ),
      ],
    );
  }
}

/// Mono code chip on a muted surface (reference `.rt-event .event-type`).
class _EventTypeChip extends StatelessWidget {
  const _EventTypeChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: DelfosSpacing.xs),
      decoration: BoxDecoration(
        color: DelfosShellColors.mutedSurface(colors.brightness),
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontFamily: 'monospace',
              fontWeight: DelfosTypography.labelWeight,
            ),
      ),
    );
  }
}

/// Meta-chips for the declarative status transition (reference
/// `.rt-event .meta-chips`).
class _MetaChips extends StatelessWidget {
  const _MetaChips({required this.event});

  final ExecutionRequestEvent event;

  @override
  Widget build(BuildContext context) {
    final reasonChip = event.reason == 'dry_run_readiness_checked';
    final transition = event.previousStatus != null || event.nextStatus != null;
    if (!reasonChip && !transition) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: DelfosSpacing.xs),
      child: Wrap(
        spacing: DelfosSpacing.xs,
        runSpacing: DelfosSpacing.xxs,
        children: [
          if (reasonChip)
            const CatalogBadge(
              label: 'dry_run',
              tone: CatalogBadgeTone.info,
              compact: true,
            ),
          if (transition)
            CatalogBadge(
              label: '${_safeOptionalDisplay(event.previousStatus) ?? '-'} → '
                  '${_safeOptionalDisplay(event.nextStatus) ?? '-'}',
              tone: executionRequestStatusTone(event.nextStatus ?? ''),
              compact: true,
            ),
        ],
      ),
    );
  }
}

/// Sanitized metadata block, shown only when the event carries metadata.
class _MetadataBlock extends StatelessWidget {
  const _MetadataBlock({required this.event});

  final ExecutionRequestEvent event;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(DelfosSpacing.sm),
      decoration: BoxDecoration(
        color: DelfosShellColors.mutedSurface(colors.brightness),
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CatalogDetailLabel(label: 'Metadata sanitizada'),
          const SizedBox(height: DelfosSpacing.xxs),
          CatalogMetadataBlock(
            values: sanitizeDeclarativeMetadata(event.metadata),
          ),
        ],
      ),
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

Color _toneColor(BuildContext context, CatalogBadgeTone tone) {
  final colors = Theme.of(context).colorScheme;
  final dark = colors.brightness == Brightness.dark;
  return switch (tone) {
    CatalogBadgeTone.success =>
      dark ? DelfosColors.successDark : DelfosColors.success,
    CatalogBadgeTone.warning =>
      dark ? DelfosColors.warningDark : DelfosColors.warning,
    CatalogBadgeTone.danger => colors.error,
    CatalogBadgeTone.info => colors.primary,
    CatalogBadgeTone.primary => colors.primary,
    CatalogBadgeTone.neutral => colors.outline,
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
