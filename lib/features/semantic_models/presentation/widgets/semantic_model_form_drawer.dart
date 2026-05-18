import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../domain/semantic_model.dart';
import 'semantic_dimension_form_state.dart';
import 'semantic_glossary_term_form_state.dart';
import 'semantic_measure_form_state.dart';
import 'semantic_model_dimensions_tab.dart';
import 'semantic_model_glossary_tab.dart';
import 'semantic_model_identity_tab.dart';
import 'semantic_model_measures_tab.dart';
import 'semantic_model_quality_tab.dart';
import 'semantic_nested_key_validator.dart';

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
    this.measures = const [],
    this.dimensions = const [],
    this.glossaryTerms = const [],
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
  final List<Map<String, Object?>> measures;
  final List<Map<String, Object?>> dimensions;
  final List<Map<String, Object?>> glossaryTerms;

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
      measures: measures,
      dimensions: dimensions,
      glossaryTerms: glossaryTerms,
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
      measures: measures,
      dimensions: dimensions,
      glossaryTerms: glossaryTerms,
    );
  }
}

/// Declarative 5-tab editor for a semantic model shell — identity, metrics,
/// dimensions, glossary and quality. Pure metadata; no engine, no execution.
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

class _SemanticModelFormDrawerState extends State<SemanticModelFormDrawer>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late final TextEditingController _modelKeyController;
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _ownerController;
  late final TextEditingController _stewardController;
  late final TextEditingController _certificationOwnerController;
  late final TextEditingController _tagsController;
  late final TextEditingController _datasetKeysController;
  late String _status;
  late final List<MeasureFormState> _measures;
  late final List<DimensionFormState> _dimensions;
  late final List<GlossaryTermFormState> _glossary;
  String? _modelKeyError;
  String? _nameError;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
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
    _measures = (model?.measures ?? const <Map<String, Object?>>[])
        .map(MeasureFormState.fromMap)
        .toList(growable: true);
    _dimensions = (model?.dimensions ?? const <Map<String, Object?>>[])
        .map(DimensionFormState.fromMap)
        .toList(growable: true);
    _glossary = (model?.glossaryTerms ?? const <Map<String, Object?>>[])
        .map(GlossaryTermFormState.fromMap)
        .toList(growable: true);
  }

  @override
  void dispose() {
    _tabController.dispose();
    for (final m in _measures) {
      m.dispose();
    }
    for (final d in _dimensions) {
      d.dispose();
    }
    for (final g in _glossary) {
      g.dispose();
    }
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

  Set<String> _measureKeys() =>
      _measures.map((m) => m.keyController.text.trim()).toSet();

  Set<String> _dimensionKeys() =>
      _dimensions.map((d) => d.keyController.text.trim()).toSet();

  List<String> _aggregatedWarnings() {
    final out = <String>[];
    for (final m in _measures) {
      out.addAll(
        measureWarnings(
          key: m.keyController.text.trim(),
          name: m.nameController.text.trim(),
          aggregation: m.aggregation,
          semanticType: m.semanticType,
          datasetKey: m.datasetKeyController.text.trim(),
        ),
      );
    }
    for (final d in _dimensions) {
      out.addAll(
        dimensionWarnings(
          key: d.keyController.text.trim(),
          name: d.nameController.text.trim(),
          semanticType: d.semanticType,
          domain: d.domain,
          cardinalityHint: d.cardinalityHint,
        ),
      );
    }
    for (final g in _glossary) {
      out.addAll(
        glossaryTermWarnings(
          key: g.keyController.text.trim(),
          name: g.nameController.text.trim(),
          description: g.descriptionController.text.trim(),
          aliases: g.aliases,
          relatedMeasureKeys: g.relatedMeasureKeys,
          relatedDimensionKeys: g.relatedDimensionKeys,
          knownMeasureKeys: _measureKeys(),
          knownDimensionKeys: _dimensionKeys(),
        ),
      );
    }
    for (final k
        in duplicateKeys(_measures.map((m) => m.keyController.text.trim()))) {
      out.add('Métrica com key duplicada: $k.');
    }
    for (final k
        in duplicateKeys(_dimensions.map((d) => d.keyController.text.trim()))) {
      out.add('Dimensão com key duplicada: $k.');
    }
    for (final k
        in duplicateKeys(_glossary.map((g) => g.keyController.text.trim()))) {
      out.add('Termo com key duplicada: $k.');
    }
    return out;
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
                  TabBar(
                    controller: _tabController,
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                    tabs: const [
                      Tab(text: 'Identidade'),
                      Tab(text: 'Métricas'),
                      Tab(text: 'Dimensões'),
                      Tab(text: 'Glossário'),
                      Tab(text: 'Qualidade'),
                    ],
                  ),
                  Divider(height: 1, color: colors.outlineVariant),
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        SemanticModelIdentityTab(
                          modelKeyController: _modelKeyController,
                          nameController: _nameController,
                          descriptionController: _descriptionController,
                          ownerController: _ownerController,
                          stewardController: _stewardController,
                          certificationOwnerController:
                              _certificationOwnerController,
                          tagsController: _tagsController,
                          datasetKeysController: _datasetKeysController,
                          status: _status,
                          onStatusChanged: (v) => setState(() => _status = v),
                          modelKeyError: _modelKeyError,
                          nameError: _nameError,
                        ),
                        SemanticModelMeasuresTab(
                          measures: _measures,
                          onAdd: () => setState(
                            () => _measures.add(MeasureFormState.empty()),
                          ),
                          onRemove: (m) => setState(() {
                            m.dispose();
                            _measures.remove(m);
                          }),
                          onChanged: () => setState(() {}),
                        ),
                        SemanticModelDimensionsTab(
                          dimensions: _dimensions,
                          onAdd: () => setState(
                            () => _dimensions.add(DimensionFormState.empty()),
                          ),
                          onRemove: (d) => setState(() {
                            d.dispose();
                            _dimensions.remove(d);
                          }),
                          onChanged: () => setState(() {}),
                        ),
                        SemanticModelGlossaryTab(
                          terms: _glossary,
                          knownMeasureKeys: _measureKeys(),
                          knownDimensionKeys: _dimensionKeys(),
                          onAdd: () => setState(
                            () => _glossary.add(GlossaryTermFormState.empty()),
                          ),
                          onRemove: (g) => setState(() {
                            g.dispose();
                            _glossary.remove(g);
                          }),
                          onChanged: () => setState(() {}),
                        ),
                        SemanticModelQualityTab(
                          measureCount: _measures.length,
                          dimensionCount: _dimensions.length,
                          glossaryCount: _glossary.length,
                          warnings: _aggregatedWarnings(),
                        ),
                      ],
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

    final hasDuplicates =
        duplicateKeys(_measures.map((m) => m.keyController.text.trim()))
                .isNotEmpty ||
            duplicateKeys(_dimensions.map((d) => d.keyController.text.trim()))
                .isNotEmpty ||
            duplicateKeys(_glossary.map((g) => g.keyController.text.trim()))
                .isNotEmpty;
    if (hasDuplicates) {
      _tabController.animateTo(4); // Qualidade tab lists the duplicate warnings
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
        measures: _measures.map((m) => m.toPayload()).toList(),
        dimensions: _dimensions.map((d) => d.toPayload()).toList(),
        glossaryTerms: _glossary.map((g) => g.toPayload()).toList(),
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

const _semanticModelStatuses = <String>[
  'draft',
  'review',
  'verified',
  'certified',
  'deprecated',
  'archived',
];
