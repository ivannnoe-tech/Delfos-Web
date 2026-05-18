import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import 'semantic_dimension_editor.dart';
import 'semantic_dimension_form_state.dart';

/// "Dimensões" tab. Stateless — the parent drawer owns the list and lifecycle.
class SemanticModelDimensionsTab extends StatelessWidget {
  const SemanticModelDimensionsTab({
    required this.dimensions,
    required this.onAdd,
    required this.onRemove,
    required this.onChanged,
    super.key,
  });

  final List<DimensionFormState> dimensions;
  final VoidCallback onAdd;
  final ValueChanged<DimensionFormState> onRemove;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(DelfosSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Dimensões declarativas. Cardinalidade é um hint, não um cálculo real.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: DelfosSpacing.sm),
          if (dimensions.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: DelfosSpacing.lg),
              child: Text('Nenhuma dimensão definida.'),
            )
          else
            for (var i = 0; i < dimensions.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: DelfosSpacing.md),
                child: SemanticDimensionEditor(
                  key: ObjectKey(dimensions[i]),
                  index: i,
                  state: dimensions[i],
                  onChanged: onChanged,
                  onRemove: () => onRemove(dimensions[i]),
                ),
              ),
          DelfosButton(
            label: 'Adicionar dimensão',
            icon: Icons.add,
            variant: DelfosButtonVariant.secondary,
            onPressed: onAdd,
          ),
        ],
      ),
    );
  }
}
