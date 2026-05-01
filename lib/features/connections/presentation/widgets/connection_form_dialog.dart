import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../domain/connection.dart';
import 'connection_form_fields.dart';
import 'connection_form_models.dart';
import 'connection_form_validators.dart';

class ConnectionFormDialog extends StatefulWidget {
  const ConnectionFormDialog({
    required this.title,
    required this.submitLabel,
    this.initialConnection,
    this.createMode = false,
    super.key,
  });

  final String title;
  final String submitLabel;
  final Connection? initialConnection;
  final bool createMode;

  @override
  State<ConnectionFormDialog> createState() => _ConnectionFormDialogState();
}

class _ConnectionFormDialogState extends State<ConnectionFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _baseUrlController;
  late final TextEditingController _credentialRefController;
  late final TextEditingController _providerController;
  late final TextEditingController _environmentController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _headersController;
  late String _type;
  late String _authType;
  late String _status;

  @override
  void initState() {
    super.initState();
    final connection = widget.initialConnection;
    _nameController = TextEditingController(text: connection?.name);
    _baseUrlController = TextEditingController(text: connection?.baseUrl);
    _credentialRefController = TextEditingController();
    _providerController = TextEditingController(
      text: _metadataString(connection, 'provider'),
    );
    _environmentController = TextEditingController(
      text: _metadataString(connection, 'environment'),
    );
    _descriptionController = TextEditingController(
      text: _metadataString(connection, 'description'),
    );
    _headersController = TextEditingController(
      text: connection?.allowedHeaders.join(', '),
    );
    _type = connectionTypes.contains(connection?.type)
        ? connection!.type
        : connectionTypes.first;
    _authType = connectionAuthTypes.contains(connection?.authType)
        ? connection!.authType
        : connectionAuthTypes.first;
    _status = connectionStatuses.contains(connection?.status)
        ? connection!.status
        : connectionStatuses.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _baseUrlController.dispose();
    _credentialRefController.dispose();
    _providerController.dispose();
    _environmentController.dispose();
    _descriptionController.dispose();
    _headersController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.createMode
                      ? 'Cadastro declarativo. Nenhum teste real sera executado.'
                      : 'Edicao restrita a metadados seguros desta fonte.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: DelfosSpacing.md),
                ConnectionTextField(
                  controller: _nameController,
                  label: 'Nome',
                  validator: requiredSafeText,
                ),
                if (widget.createMode) ...[
                  const SizedBox(height: DelfosSpacing.sm),
                  ConnectionTextField(
                    controller: _baseUrlController,
                    label: 'URL base declarativa',
                    helperText:
                        'Use apenas a URL base. Nao informe credenciais reais.',
                    validator: validConnectionUrl,
                  ),
                  const SizedBox(height: DelfosSpacing.sm),
                  ConnectionDropdownField(
                    label: 'Tipo',
                    value: _type,
                    values: connectionTypes,
                    onChanged: (value) => setState(() => _type = value),
                  ),
                  const SizedBox(height: DelfosSpacing.sm),
                  ConnectionDropdownField(
                    label: 'Auth declarativo',
                    value: _authType,
                    values: connectionAuthTypes,
                    onChanged: (value) => setState(() => _authType = value),
                  ),
                  const SizedBox(height: DelfosSpacing.sm),
                  ConnectionTextField(
                    controller: _credentialRefController,
                    label: 'credentialRef opcional',
                    helperText:
                        'Referencia tecnica existente. Esta tela nao cria credencial.',
                    validator: safeOptionalReference,
                  ),
                ],
                const SizedBox(height: DelfosSpacing.sm),
                ConnectionDropdownField(
                  label: 'Status',
                  value: _status,
                  values: connectionStatuses,
                  onChanged: (value) => setState(() => _status = value),
                ),
                const SizedBox(height: DelfosSpacing.sm),
                ConnectionTextField(
                  controller: _providerController,
                  label: 'Provider/sistema',
                  validator: safeOptionalText,
                ),
                const SizedBox(height: DelfosSpacing.sm),
                ConnectionTextField(
                  controller: _environmentController,
                  label: 'Ambiente',
                  validator: safeOptionalText,
                ),
                const SizedBox(height: DelfosSpacing.sm),
                ConnectionTextField(
                  controller: _descriptionController,
                  label: 'Descricao',
                  maxLines: 3,
                  validator: safeOptionalText,
                ),
                const SizedBox(height: DelfosSpacing.sm),
                ConnectionTextField(
                  controller: _headersController,
                  label: 'Headers permitidos',
                  helperText: 'Separe nomes por virgula. Ex: x-client-id',
                  validator: validHeaderList,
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
          label: widget.submitLabel,
          icon: Icons.check,
          onPressed: _submit,
        ),
      ],
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    Navigator.of(context).pop(
      ConnectionFormResult(
        name: _nameController.text.trim(),
        type: widget.createMode ? _type : null,
        baseUrl: widget.createMode ? _baseUrlController.text.trim() : null,
        authType: widget.createMode ? _authType : null,
        credentialRef: widget.createMode
            ? _credentialRefController.text.trim().nullIfEmpty
            : null,
        allowedHeaders: _headersController.text.split(',').map((value) {
          return value.trim();
        }).where((value) {
          return value.isNotEmpty;
        }).toList(growable: false),
        metadata: sanitizeConnectionMetadata({
          'provider': _providerController.text,
          'environment': _environmentController.text,
          'description': _descriptionController.text,
        }),
        status: _status,
      ),
    );
  }

  String? _metadataString(Connection? connection, String key) {
    final value = connection?.metadata[key];
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
    return null;
  }
}

extension on String {
  String? get nullIfEmpty {
    final normalized = trim();
    return normalized.isEmpty ? null : normalized;
  }
}
