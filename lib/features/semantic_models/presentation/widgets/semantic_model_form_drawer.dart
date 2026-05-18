import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../domain/semantic_model.dart';

const _semanticModelStatuses = <String>[
  'draft',
  'review',
  'verified',
  'certified',
  'deprecated',
  'archived',
];

/// Result of the semantic model form — a declarative model shell.
class SemanticModelFormResult {
  const SemanticModelFormResult({
    required this.modelKey,
    required this.name,
    required this.status,
    required this.datasetKeys,
    required this.tags,
    this.description,
    this.owner,
    this.steward,
    this.certificationOwner,
  });

  final String modelKey;
  final String name;
  final String? description;
  final String status;
  final List<String> datasetKeys;
  final String? owner;
  final String? steward;
  final String? certificationOwner;
  final List<String> tags;

  SemanticModelDraft toDraft(String tenantId) {
    return SemanticModelDraft(
      tenantId: tenantId,
      modelKey: modelKey,
      name: name,
      description: description,
      status: status,
      datasetKeys: datasetKeys,
      owner: owner,
      steward: steward,
      certificationOwner: certificationOwner,
      tags: tags,
    );
  }

  SemanticModelUpdate toUpdate() {
    return SemanticModelUpdate(
      modelKey: modelKey,
      name: name,
      description: description,
      status: status,
      datasetKeys: datasetKeys,
      owner: owner,
      steward: steward,
      certificationOwner: certificationOwner,
      tags: tags,
    );
  }
}

/// Declarative editor for the semantic model shell — identity, governance and
/// related datasets. Measures, dimensions and glossary terms are shown in the
/// detail panel; a visual nested editor is a future iteration.
class SemanticModelFormDrawer extends StatefulWidget {
  const SemanticModelFormDrawer({
    required this.title,
    required this.submitLabel,
    this.initialModel,
    super.key,
  });

  final String title;
  final String submitLabel;
  final SemanticModel? initialModel;

  static Future<SemanticModelFormResult?> show(
    BuildContext outerContext, {
    required String title,
    required String submitLabel,
    SemanticModel? initialModel,
  }) {
    return showGeneralDialog<SemanticModelFormResult>(
      context: outerContext,
      barrierDismissible: true,
      barrierLabel: 'Fechar painel',
      barrierColor: DelfosColors.scrim,
      transitionDuration: DelfosDurations.normal,
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1, 0),
            end: Offset.zero,
          ).animate(
            CurvedAnimation(
              parent: animation,
              curve: DelfosCurves.defaultCurve,
            ),
          ),
          child: child,
        );
      },
      pageBuilder: (context, animation, secondaryAnimation) {
        return Align(
          alignment: Alignment.centerRight,
          child: SemanticModelFormDrawer(
            title: title,
            submitLabel: submitLabel,
            initialModel: initialModel,
          ),
        );
      },
    );
  }

  @override
  State<SemanticModelFormDrawer> createState() =>
      _SemanticModelFormDrawerState();
}

class _SemanticModelFormDrawerState extends State<SemanticModelFormDrawer> {
  late final TextEditingController _modelKeyController;
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _ownerController;
  late final TextEditingController _stewardController;
  late final TextEditingController _certificationOwnerController;
  late final TextEditingController _tagsController;
  late final TextEditingController _datasetKeysController;
  late String _status;
  String? _modelKeyError;
  String? _nameError;

  @override
  void initState() {
    super.initState();
    final model = widget.initialModel;
    _modelKeyController = TextEditingController(text: model?.modelKey);
    _nameController = TextEditingController(text: model?.name);
    _descriptionController = TextEditingController(text: model?.description);
    _ownerController = TextEditingController(text: model?.owner);
    _stewardController = TextEditingController(text: model?.steward);
    _certificationOwnerController =
        TextEditingController(text: model?.certificationOwner);
    _tagsController = TextEditingController(text: model?.tags.join(', '));
    _datasetKeysController =
        TextEditingController(text: model?.datasetKeys.join(', '));
    _status = _semanticModelStatuses.contains(model?.status)
        ? model!.status
        : _semanticModelStatuses.first;
  }

  @override
  void dispose() {
    _modelKeyController.dispose();
    _nameController.dispose();
    _descriptionController.dispose();
    _ownerController.dispose();
    _stewardController.dispose();
    _certificationOwnerController.dispose();
    _tagsController.dispose();
    _datasetKeysController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Material(
      color: colors.surface,
      child: SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * 0.95,
          ),
          child: SizedBox(
            width: 640,
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border(left: BorderSide(color: colors.outlineVariant)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      DelfosSpacing.lg,
                      DelfosSpacing.lg,
                      DelfosSpacing.sm,
                      DelfosSpacing.sm,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Semantics(
                            header: true,
                            child: Text(
                              widget.title,
                              style: theme.textTheme.titleLarge,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Fechar',
                          icon: const Icon(Icons.close, size: 20),
                          visualDensity: VisualDensity.compact,
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                  ),
                  Divider(height: 1, color: colors.outlineVariant),
                  Expanded(
                    child: SingleChildScrollView(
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
                            controller: _modelKeyController,
                            helperText:
                                'Chave estável, ex: comercial_semantico.',
                            errorText: _modelKeyError,
                          ),
                          const SizedBox(height: DelfosSpacing.sm),
                          DelfosInput(
                            label: 'Nome',
                            controller: _nameController,
                            errorText: _nameError,
                          ),
                          const SizedBox(height: DelfosSpacing.sm),
                          DelfosInput(
                            label: 'Descrição',
                            controller: _descriptionController,
                            maxLines: 3,
                          ),
                          const SizedBox(height: DelfosSpacing.sm),
                          DelfosSelect<String>(
                            label: 'Status',
                            value: _status,
                            options: [
                              for (final status in _semanticModelStatuses)
                                DelfosSelectOption(
                                  value: status,
                                  label: status,
                                ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _status = value);
                              }
                            },
                          ),
                          const SizedBox(height: DelfosSpacing.sm),
                          DelfosInput(
                            label: 'Datasets relacionados',
                            controller: _datasetKeysController,
                            helperText: 'Dataset keys separadas por vírgula.',
                          ),
                          const SizedBox(height: DelfosSpacing.sm),
                          DelfosInput(
                            label: 'Owner',
                            controller: _ownerController,
                          ),
                          const SizedBox(height: DelfosSpacing.sm),
                          DelfosInput(
                            label: 'Steward',
                            controller: _stewardController,
                          ),
                          const SizedBox(height: DelfosSpacing.sm),
                          DelfosInput(
                            label: 'Certification owner',
                            controller: _certificationOwnerController,
                          ),
                          const SizedBox(height: DelfosSpacing.sm),
                          DelfosInput(
                            label: 'Tags',
                            controller: _tagsController,
                            helperText: 'Separadas por vírgula.',
                          ),
                        ],
                      ),
                    ),
                  ),
                  Divider(height: 1, color: colors.outlineVariant),
                  Container(
                    color: DelfosShellColors.mutedSurface(theme.brightness),
                    padding: const EdgeInsets.symmetric(
                      horizontal: DelfosSpacing.lg,
                      vertical: DelfosSpacing.md,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        DelfosButton(
                          label: 'Cancelar',
                          onPressed: () => Navigator.of(context).pop(),
                          variant: DelfosButtonVariant.ghost,
                        ),
                        const SizedBox(width: DelfosSpacing.sm),
                        DelfosButton(
                          label: widget.submitLabel,
                          icon: Icons.check,
                          onPressed: _submit,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _submit() {
    final modelKey = _modelKeyController.text.trim();
    final name = _nameController.text.trim();

    setState(() {
      _modelKeyError = modelKey.isEmpty ? 'Informe a model key.' : null;
      _nameError = name.isEmpty ? 'Informe o nome.' : null;
    });
    if (modelKey.isEmpty || name.isEmpty) {
      return;
    }

    Navigator.of(context).pop(
      SemanticModelFormResult(
        modelKey: modelKey,
        name: name,
        description: _optionalText(_descriptionController.text),
        status: _status,
        datasetKeys: _csvValues(_datasetKeysController.text),
        owner: _optionalText(_ownerController.text),
        steward: _optionalText(_stewardController.text),
        certificationOwner: _optionalText(_certificationOwnerController.text),
        tags: _csvValues(_tagsController.text),
      ),
    );
  }

  String? _optionalText(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  List<String> _csvValues(String value) {
    return value
        .split(',')
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList(growable: false);
  }
}
