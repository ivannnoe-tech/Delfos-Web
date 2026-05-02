import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/security/sensitive_values.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../../data_catalog/domain/dashboard_definition.dart';
import '../../../data_catalog/domain/query_definition.dart';
import '../../../report_definitions/domain/report_definition.dart';
import '../../domain/execution_request.dart';
import 'execution_request_foundation_notice.dart';

class ExecutionRequestCreateDialog extends StatefulWidget {
  const ExecutionRequestCreateDialog({
    required this.queries,
    required this.dashboards,
    required this.reports,
    super.key,
  });

  final List<QueryDefinition> queries;
  final List<DashboardDefinition> dashboards;
  final List<ReportDefinition> reports;

  @override
  State<ExecutionRequestCreateDialog> createState() =>
      _ExecutionRequestCreateDialogState();
}

class _ExecutionRequestCreateDialogState
    extends State<ExecutionRequestCreateDialog> {
  final _formKey = GlobalKey<FormState>();
  final _metadataController = TextEditingController();
  String _kind = 'query';
  String _mode = 'future_runtime';
  String? _queryDefinitionId;
  String? _dashboardDefinitionId;
  String? _reportDefinitionId;

  @override
  void dispose() {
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
      title: const Text('Nova solicitação declarativa'),
      content: SizedBox(
        width: dialogWidth,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ExecutionRequestFoundationNotice(),
                const SizedBox(height: DelfosSpacing.md),
                Wrap(
                  spacing: DelfosSpacing.md,
                  runSpacing: DelfosSpacing.sm,
                  children: [
                    SizedBox(
                      width: 220,
                      child: DropdownButtonFormField<String>(
                        initialValue: _kind,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'Kind'),
                        items: [
                          for (final kind in executionRequestKinds)
                            DropdownMenuItem(value: kind, child: Text(kind)),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _kind = value);
                          }
                        },
                      ),
                    ),
                    SizedBox(
                      width: 220,
                      child: DropdownButtonFormField<String>(
                        initialValue: _mode,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'Mode'),
                        items: [
                          for (final mode in executionRequestModes)
                            DropdownMenuItem(value: mode, child: Text(mode)),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _mode = value);
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: DelfosSpacing.sm),
                _ReferenceField(
                  label: 'Query definition obrigatória',
                  visible: _kind == 'query',
                  value: _queryDefinitionId,
                  items: [
                    for (final query in widget.queries)
                      _ReferenceOption(
                        value: query.id,
                        label: '${query.name} (${query.queryKey})',
                      ),
                  ],
                  onChanged: (value) => setState(() {
                    _queryDefinitionId = value;
                  }),
                ),
                _ReferenceField(
                  label: 'Dashboard definition obrigatória',
                  visible: _kind == 'dashboard',
                  value: _dashboardDefinitionId,
                  items: [
                    for (final dashboard in widget.dashboards)
                      _ReferenceOption(
                        value: dashboard.id,
                        label: '${dashboard.name} (${dashboard.dashboardKey})',
                      ),
                  ],
                  onChanged: (value) => setState(() {
                    _dashboardDefinitionId = value;
                  }),
                ),
                _ReferenceField(
                  label: 'Report definition obrigatória',
                  visible: _kind == 'report',
                  value: _reportDefinitionId,
                  items: [
                    for (final report in widget.reports)
                      _ReferenceOption(
                        value: report.id,
                        label: '${report.name} (${report.reportKey})',
                      ),
                  ],
                  onChanged: (value) => setState(() {
                    _reportDefinitionId = value;
                  }),
                ),
                const SizedBox(height: DelfosSpacing.sm),
                TextFormField(
                  controller: _metadataController,
                  decoration: const InputDecoration(
                    labelText: 'Metadata segura JSON opcional',
                    helperText:
                        'Objeto declarativo. Chaves sensíveis serão omitidas.',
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
          label: 'Criar solicitação',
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
      return 'Informe um JSON object válido.';
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    Navigator.of(context).pop(
      ExecutionRequestFormResult(
        kind: _kind,
        mode: _mode,
        queryDefinitionId: _kind == 'query' ? _queryDefinitionId : null,
        dashboardDefinitionId:
            _kind == 'dashboard' ? _dashboardDefinitionId : null,
        reportDefinitionId: _kind == 'report' ? _reportDefinitionId : null,
        metadata: _parseMetadata(_metadataController.text),
      ),
    );
  }
}

class ExecutionRequestFormResult {
  const ExecutionRequestFormResult({
    required this.kind,
    required this.mode,
    required this.metadata,
    this.queryDefinitionId,
    this.dashboardDefinitionId,
    this.reportDefinitionId,
  });

  final String kind;
  final String mode;
  final String? queryDefinitionId;
  final String? dashboardDefinitionId;
  final String? reportDefinitionId;
  final Map<String, Object?> metadata;

  ExecutionRequestDraft toDraft(String tenantId) {
    return ExecutionRequestDraft(
      tenantId: tenantId,
      kind: kind,
      mode: mode,
      queryDefinitionId: queryDefinitionId,
      dashboardDefinitionId: dashboardDefinitionId,
      reportDefinitionId: reportDefinitionId,
      metadata: metadata,
    );
  }
}

class RuntimeReferences {
  const RuntimeReferences({
    required this.queries,
    required this.dashboards,
    required this.reports,
  });

  final List<QueryDefinition> queries;
  final List<DashboardDefinition> dashboards;
  final List<ReportDefinition> reports;
}

class _ReferenceField extends StatelessWidget {
  const _ReferenceField({
    required this.label,
    required this.visible,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final bool visible;
  final String? value;
  final List<_ReferenceOption> items;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    if (!visible) {
      return const SizedBox.shrink();
    }

    return DropdownButtonFormField<String>(
      initialValue: value ?? '',
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: [
        const DropdownMenuItem(
          value: '',
          child: Text('Selecione uma referência'),
        ),
        for (final item in items)
          DropdownMenuItem(value: item.value, child: Text(item.label)),
      ],
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Selecione a referência obrigatória para este kind.';
        }
        return null;
      },
      onChanged: (value) =>
          onChanged(value?.trim().isEmpty ?? true ? null : value),
    );
  }
}

class _ReferenceOption {
  const _ReferenceOption({required this.value, required this.label});

  final String value;
  final String label;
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
