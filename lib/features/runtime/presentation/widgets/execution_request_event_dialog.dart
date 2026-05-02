import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/security/sensitive_values.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../domain/execution_request.dart';
import '../../domain/execution_request_event.dart';

class ExecutionRequestEventDialog extends StatefulWidget {
  const ExecutionRequestEventDialog({super.key});

  @override
  State<ExecutionRequestEventDialog> createState() =>
      _ExecutionRequestEventDialogState();
}

class _ExecutionRequestEventDialogState
    extends State<ExecutionRequestEventDialog> {
  final _formKey = GlobalKey<FormState>();
  final _messageController = TextEditingController();
  final _reasonController =
      TextEditingController(text: 'runtime_foundation_only');
  final _metadataController =
      TextEditingController(text: '{"origin":"admin_console"}');
  String _eventType = 'note_added';
  String? _nextStatus;

  @override
  void dispose() {
    _messageController.dispose();
    _reasonController.dispose();
    _metadataController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dialogWidth = math.min(
      760.0,
      math.max(280.0, MediaQuery.sizeOf(context).width - 48),
    );

    return AlertDialog(
      title: const Text('Evento administrativo'),
      content: SizedBox(
        width: dialogWidth,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _EventFoundationNotice(),
                const SizedBox(height: DelfosSpacing.md),
                Wrap(
                  spacing: DelfosSpacing.md,
                  runSpacing: DelfosSpacing.sm,
                  children: [
                    SizedBox(
                      width: 260,
                      child: DropdownButtonFormField<String>(
                        initialValue: _eventType,
                        isExpanded: true,
                        decoration:
                            const InputDecoration(labelText: 'Event type'),
                        items: [
                          for (final type
                              in creatableExecutionRequestEventTypes)
                            DropdownMenuItem(value: type, child: Text(type)),
                        ],
                        onChanged: (value) {
                          if (value == null) {
                            return;
                          }
                          setState(() {
                            _eventType = value;
                            if (_eventType != 'status_changed') {
                              _nextStatus = null;
                            }
                          });
                        },
                      ),
                    ),
                    if (_eventType == 'status_changed')
                      SizedBox(
                        width: 260,
                        child: DropdownButtonFormField<String>(
                          initialValue: _nextStatus,
                          isExpanded: true,
                          decoration:
                              const InputDecoration(labelText: 'Next status'),
                          items: [
                            for (final status in executionRequestStatuses)
                              DropdownMenuItem(
                                value: status,
                                child: Text(status),
                              ),
                          ],
                          validator: (value) {
                            if (_eventType == 'status_changed' &&
                                (value == null || value.trim().isEmpty)) {
                              return 'nextStatus e obrigatorio.';
                            }
                            return null;
                          },
                          onChanged: (value) {
                            setState(() => _nextStatus = value);
                          },
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: DelfosSpacing.sm),
                TextFormField(
                  controller: _messageController,
                  decoration: const InputDecoration(
                    labelText: 'Message segura opcional',
                    helperText: 'Textos com aparencia sensivel serao omitidos.',
                  ),
                  maxLength: 500,
                  maxLines: 3,
                ),
                const SizedBox(height: DelfosSpacing.sm),
                TextFormField(
                  controller: _reasonController,
                  decoration: const InputDecoration(
                    labelText: 'Reason segura opcional',
                    helperText: 'Nao informe tokens, senhas ou API keys.',
                  ),
                  maxLength: 240,
                ),
                const SizedBox(height: DelfosSpacing.sm),
                TextFormField(
                  controller: _metadataController,
                  decoration: const InputDecoration(
                    labelText: 'Metadata sanitizada JSON opcional',
                    helperText:
                        'Objeto foundation. Chaves sensiveis serao omitidas.',
                  ),
                  maxLines: 5,
                  validator: _validMetadata,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        DelfosButton(
          label: 'Cancelar',
          onPressed: () => Navigator.of(context).pop(),
          variant: DelfosButtonVariant.ghost,
        ),
        DelfosButton(
          label: 'Registrar evento',
          icon: Icons.check,
          onPressed: _submit,
        ),
      ],
    );
  }

  String? _validMetadata(String? value) {
    try {
      _parseMetadata(value ?? '');
      return null;
    } catch (_) {
      return 'Informe um JSON object valido.';
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    Navigator.of(context).pop(
      ExecutionRequestEventFormResult(
        eventType: _eventType,
        nextStatus: _eventType == 'status_changed' ? _nextStatus : null,
        message: _safeOptionalText(_messageController.text),
        reason: _safeOptionalText(_reasonController.text),
        metadata: _parseMetadata(_metadataController.text),
      ),
    );
  }
}

class ExecutionRequestEventFormResult {
  const ExecutionRequestEventFormResult({
    required this.eventType,
    required this.metadata,
    this.nextStatus,
    this.message,
    this.reason,
  });

  final String eventType;
  final String? nextStatus;
  final String? message;
  final String? reason;
  final Map<String, Object?> metadata;

  ExecutionRequestEventDraft toDraft(String tenantId) {
    return ExecutionRequestEventDraft(
      tenantId: tenantId,
      eventType: eventType,
      nextStatus: nextStatus,
      message: message,
      reason: reason,
      metadata: metadata,
    );
  }
}

class _EventFoundationNotice extends StatelessWidget {
  const _EventFoundationNotice();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.primaryContainer.withValues(alpha: 0.32),
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(DelfosSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Evento administrativo',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: DelfosTypography.titleWeight,
                  ),
            ),
            const SizedBox(height: DelfosSpacing.xs),
            Text(
              'Timeline foundation. Nao executa runtime real. Nenhum conector sera chamado. Nenhuma query sera executada.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

Map<String, Object?> _parseMetadata(String value) {
  final normalized = value.trim();
  if (normalized.isEmpty) {
    return const {};
  }
  final decoded = jsonDecode(normalized);
  if (decoded is! Map) {
    throw const FormatException('JSON object esperado.');
  }
  return sanitizeDeclarativeMetadata(_normalizeMap(decoded));
}

Map<String, Object?> _normalizeMap(Map<Object?, Object?> values) {
  return {
    for (final entry in values.entries)
      entry.key.toString(): _normalizeValue(entry.value),
  };
}

Object? _normalizeValue(Object? value) {
  if (value is Map) {
    return _normalizeMap(value);
  }
  if (value is List) {
    return value.map(_normalizeValue).toList(growable: false);
  }
  return value;
}

String? _safeOptionalText(String value) {
  final normalized = value.trim();
  if (normalized.isEmpty) {
    return null;
  }
  final sanitized = sanitizeDeclarativeText(normalized);
  return sanitized == sensitiveValuePlaceholder ? null : sanitized;
}
