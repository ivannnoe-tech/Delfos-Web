import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';

const _semanticModelStatuses = <String>[
  'draft',
  'review',
  'verified',
  'certified',
  'deprecated',
  'archived',
];

/// "Identidade" tab — stateless relocation of the identity/governance field
/// column that previously lived inside [SemanticModelFormDrawer].
///
/// Wraps the field list in its own [SingleChildScrollView] so it can be used
/// as a [TabBarView] child. All state is owned by the parent drawer.
class SemanticModelIdentityTab extends StatelessWidget {
  const SemanticModelIdentityTab({
    required this.modelKeyController,
    required this.nameController,
    required this.descriptionController,
    required this.ownerController,
    required this.stewardController,
    required this.certificationOwnerController,
    required this.tagsController,
    required this.datasetKeysController,
    required this.status,
    required this.onStatusChanged,
    this.modelKeyError,
    this.nameError,
    super.key,
  });

  final TextEditingController modelKeyController;
  final TextEditingController nameController;
  final TextEditingController descriptionController;
  final TextEditingController ownerController;
  final TextEditingController stewardController;
  final TextEditingController certificationOwnerController;
  final TextEditingController tagsController;
  final TextEditingController datasetKeysController;
  final String status;
  final ValueChanged<String> onStatusChanged;
  final String? modelKeyError;
  final String? nameError;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(DelfosSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PhaseSafeNotice(
            kind: PhaseNoticeKind.metadataOnly,
            message:
                'Modelo semântico declarativo. Sem semantic '
                'engine, SQL ou execução real.',
          ),
          const SizedBox(height: DelfosSpacing.md),
          DelfosInput(
            label: 'Model key',
            controller: modelKeyController,
            helperText: 'Chave estável, ex: comercial_semantico.',
            errorText: modelKeyError,
          ),
          const SizedBox(height: DelfosSpacing.sm),
          DelfosInput(
            label: 'Nome',
            controller: nameController,
            errorText: nameError,
          ),
          const SizedBox(height: DelfosSpacing.sm),
          DelfosInput(
            label: 'Descrição',
            controller: descriptionController,
            maxLines: 3,
          ),
          const SizedBox(height: DelfosSpacing.sm),
          DelfosSelect<String>(
            label: 'Status',
            value: status,
            options: [
              for (final s in _semanticModelStatuses)
                DelfosSelectOption(
                  value: s,
                  label: s,
                ),
            ],
            onChanged: (value) {
              if (value != null) {
                onStatusChanged(value);
              }
            },
          ),
          const SizedBox(height: DelfosSpacing.sm),
          DelfosInput(
            label: 'Datasets relacionados',
            controller: datasetKeysController,
            helperText: 'Dataset keys separadas por vírgula.',
          ),
          const SizedBox(height: DelfosSpacing.sm),
          DelfosInput(
            label: 'Owner',
            controller: ownerController,
          ),
          const SizedBox(height: DelfosSpacing.sm),
          DelfosInput(
            label: 'Steward',
            controller: stewardController,
          ),
          const SizedBox(height: DelfosSpacing.sm),
          DelfosInput(
            label: 'Certification owner',
            controller: certificationOwnerController,
          ),
          const SizedBox(height: DelfosSpacing.sm),
          DelfosInput(
            label: 'Tags',
            controller: tagsController,
            helperText: 'Separadas por vírgula.',
          ),
        ],
      ),
    );
  }
}
