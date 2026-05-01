import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../../credentials/domain/credential.dart';

class ConnectionCredentialSelectorDialog extends StatelessWidget {
  const ConnectionCredentialSelectorDialog({
    required this.credentials,
    super.key,
  });

  final List<Credential> credentials;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Associar credencial'),
      content: SizedBox(
        width: 620,
        child: credentials.isEmpty
            ? const DelfosEmptyState(
                title: 'Nenhuma credencial disponivel',
                description:
                    'Cadastre uma credencial protegida antes de associar a uma fonte.',
              )
            : SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Escolha uma credencial existente. Nenhum segredo sera exibido ou testado.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                      ),
                    ),
                    const SizedBox(height: DelfosSpacing.md),
                    for (final credential in credentials) ...[
                      _CredentialOption(credential: credential),
                      if (credential != credentials.last)
                        const SizedBox(height: DelfosSpacing.sm),
                    ],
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
      ],
    );
  }
}

class _CredentialOption extends StatelessWidget {
  const _CredentialOption({required this.credential});

  final Credential credential;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
        onTap: () => Navigator.of(context).pop(credential),
        child: Padding(
          padding: const EdgeInsets.all(DelfosSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      credential.name,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: DelfosTypography.titleWeight,
                          ),
                    ),
                  ),
                  const SizedBox(width: DelfosSpacing.sm),
                  CatalogBadge(
                    label: credential.status,
                    tone: statusTone(credential.status),
                  ),
                ],
              ),
              const SizedBox(height: DelfosSpacing.xs),
              Wrap(
                spacing: DelfosSpacing.xs,
                runSpacing: DelfosSpacing.xs,
                children: [
                  CatalogBadge(
                    label: credential.type,
                    tone: typeTone(credential.type),
                  ),
                  CatalogBadge(
                    label: credential.safeProvider,
                    tone: CatalogBadgeTone.neutral,
                  ),
                ],
              ),
              const SizedBox(height: DelfosSpacing.sm),
              CatalogDetailRow(
                label: 'credentialRef',
                value: credential.credentialRef,
                monospace: true,
              ),
              CatalogDetailRow(
                label: 'Masked preview',
                value: credential.maskedPreview,
                monospace: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
