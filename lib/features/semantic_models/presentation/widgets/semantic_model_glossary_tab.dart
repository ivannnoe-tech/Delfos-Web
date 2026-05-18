import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import 'semantic_glossary_term_editor.dart';
import 'semantic_glossary_term_form_state.dart';

/// "Glossário" tab. Stateless — the parent drawer owns the list and lifecycle.
class SemanticModelGlossaryTab extends StatelessWidget {
  const SemanticModelGlossaryTab({
    required this.terms,
    required this.knownMeasureKeys,
    required this.knownDimensionKeys,
    required this.onAdd,
    required this.onRemove,
    required this.onChanged,
    super.key,
  });

  final List<GlossaryTermFormState> terms;
  final Set<String> knownMeasureKeys;
  final Set<String> knownDimensionKeys;
  final VoidCallback onAdd;
  final ValueChanged<GlossaryTermFormState> onRemove;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(DelfosSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Termos de glossário declarativos. Alimentam governança; não ativam IA real.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: DelfosSpacing.sm),
          if (terms.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: DelfosSpacing.lg),
              child: Text('Nenhum termo de glossário definido.'),
            )
          else
            for (var i = 0; i < terms.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: DelfosSpacing.md),
                child: SemanticGlossaryTermEditor(
                  key: ObjectKey(terms[i]),
                  index: i,
                  state: terms[i],
                  knownMeasureKeys: knownMeasureKeys,
                  knownDimensionKeys: knownDimensionKeys,
                  onChanged: onChanged,
                  onRemove: () => onRemove(terms[i]),
                ),
              ),
          DelfosButton(
            label: 'Adicionar termo',
            icon: Icons.add,
            variant: DelfosButtonVariant.secondary,
            onPressed: onAdd,
          ),
        ],
      ),
    );
  }
}
