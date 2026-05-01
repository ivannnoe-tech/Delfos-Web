import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import 'credential_form_models.dart';
import 'credential_form_validators.dart';

class CredentialFormDialog extends StatefulWidget {
  const CredentialFormDialog({super.key});

  @override
  State<CredentialFormDialog> createState() => _CredentialFormDialogState();
}

class _CredentialFormDialogState extends State<CredentialFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _providerController = TextEditingController();
  final _connectionIdController = TextEditingController();
  final _secretController = TextEditingController();
  String _type = credentialTypes.first;

  @override
  void dispose() {
    _nameController.dispose();
    _providerController.dispose();
    _connectionIdController.dispose();
    _secretController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nova credencial protegida'),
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
                  'O segredo e enviado somente para a API. A resposta mostra '
                  'apenas credentialRef e maskedPreview quando disponivel.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: DelfosSpacing.md),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Nome'),
                  validator: requiredSafeCredentialText,
                ),
                const SizedBox(height: DelfosSpacing.sm),
                DropdownButtonFormField<String>(
                  initialValue: _type,
                  decoration: const InputDecoration(labelText: 'Tipo'),
                  items: [
                    for (final type in credentialTypes)
                      DropdownMenuItem(value: type, child: Text(type)),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _type = value);
                    }
                  },
                ),
                const SizedBox(height: DelfosSpacing.sm),
                TextFormField(
                  controller: _providerController,
                  decoration: const InputDecoration(
                    labelText: 'Provider/sistema',
                    helperText: 'Opcional. Use apenas identificador seguro.',
                  ),
                  validator: safeCredentialOptionalText,
                ),
                const SizedBox(height: DelfosSpacing.sm),
                TextFormField(
                  controller: _connectionIdController,
                  decoration: const InputDecoration(
                    labelText: 'Connection ID opcional',
                    helperText:
                        'ObjectId da connection declarativa, se houver.',
                  ),
                  validator: safeOptionalMongoId,
                ),
                const SizedBox(height: DelfosSpacing.sm),
                TextFormField(
                  controller: _secretController,
                  obscureText: true,
                  enableSuggestions: false,
                  autocorrect: false,
                  decoration: const InputDecoration(
                    labelText: 'Segredo write-only',
                    helperText:
                        'Nunca sera exibido depois do envio nem salvo localmente.',
                  ),
                  validator: requiredSecretValue,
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
          label: 'Criar',
          icon: Icons.key_outlined,
          onPressed: _submit,
        ),
      ],
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final result = CredentialFormResult(
      name: _nameController.text.trim(),
      type: _type,
      provider: _providerController.text.trim().nullIfEmpty,
      connectionId: _connectionIdController.text.trim().nullIfEmpty,
      secretValue: _secretController.text,
    );
    _secretController.clear();
    Navigator.of(context).pop(result);
  }
}

class CredentialSecretDialog extends StatefulWidget {
  const CredentialSecretDialog({
    required this.credentialName,
    super.key,
  });

  final String credentialName;

  @override
  State<CredentialSecretDialog> createState() => _CredentialSecretDialogState();
}

class _CredentialSecretDialogState extends State<CredentialSecretDialog> {
  final _formKey = GlobalKey<FormState>();
  final _secretController = TextEditingController();

  @override
  void dispose() {
    _secretController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Rotacionar segredo'),
      content: SizedBox(
        width: 520,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.credentialName,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: DelfosSpacing.xs),
              Text(
                'Informe o novo valor apenas para envio. O valor atual nunca '
                'e retornado pela API.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: DelfosSpacing.md),
              TextFormField(
                controller: _secretController,
                obscureText: true,
                enableSuggestions: false,
                autocorrect: false,
                decoration: const InputDecoration(
                  labelText: 'Novo segredo write-only',
                ),
                validator: requiredSecretValue,
              ),
            ],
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
          label: 'Rotacionar',
          icon: Icons.sync_lock_outlined,
          onPressed: _submit,
        ),
      ],
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final result = CredentialSecretResult(secretValue: _secretController.text);
    _secretController.clear();
    Navigator.of(context).pop(result);
  }
}

extension on String {
  String? get nullIfEmpty {
    final normalized = trim();
    return normalized.isEmpty ? null : normalized;
  }
}
