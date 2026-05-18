import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import 'semantic_measure_editor.dart';
import 'semantic_measure_form_state.dart';

/// "Métricas" tab. Stateless — the parent drawer owns the list and lifecycle.
class SemanticModelMeasuresTab extends StatelessWidget {
  const SemanticModelMeasuresTab({
    required this.measures,
    required this.onAdd,
    required this.onRemove,
    required this.onChanged,
    super.key,
  });

  final List<MeasureFormState> measures;
  final VoidCallback onAdd;
  final ValueChanged<MeasureFormState> onRemove;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(DelfosSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Métricas declarativas. Nenhuma fórmula é avaliada, nenhuma query '
            'é executada.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: DelfosSpacing.sm),
          if (measures.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: DelfosSpacing.lg),
              child: Text('Nenhuma métrica definida.'),
            )
          else
            for (var i = 0; i < measures.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: DelfosSpacing.md),
                child: SemanticMeasureEditor(
                  key: ObjectKey(measures[i]),
                  index: i,
                  state: measures[i],
                  onChanged: onChanged,
                  onRemove: () => onRemove(measures[i]),
                ),
              ),
          DelfosButton(
            label: 'Adicionar métrica',
            icon: Icons.add,
            variant: DelfosButtonVariant.secondary,
            onPressed: onAdd,
          ),
        ],
      ),
    );
  }
}
