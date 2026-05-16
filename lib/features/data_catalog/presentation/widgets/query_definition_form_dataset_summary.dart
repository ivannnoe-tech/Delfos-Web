import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/security/sensitive_values.dart';
import '../../../../core/theme/tokens.dart';
import '../../application/dataset_field_mappings_provider.dart';
import '../../domain/dataset.dart';

class QueryDefinitionDatasetSelector extends StatelessWidget {
  const QueryDefinitionDatasetSelector({
    required this.datasets,
    required this.selectedDatasetId,
    required this.onChanged,
    super.key,
  });

  final List<Dataset> datasets;
  final String? selectedDatasetId;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final hasSelected = selectedDatasetId != null &&
        datasets.any((dataset) => dataset.id == selectedDatasetId);

    return DropdownButtonFormField<String>(
      initialValue: selectedDatasetId,
      decoration: const InputDecoration(
        labelText: 'Dataset',
        helperText: 'Contrato exige datasetId para criar query definition.',
      ),
      items: [
        if (selectedDatasetId != null && !hasSelected)
          DropdownMenuItem(
            value: selectedDatasetId,
            child: Text(
              'Dataset nao resolvido: ${sanitizeDeclarativeText(selectedDatasetId!)}',
              overflow: TextOverflow.ellipsis,
            ),
          ),
        for (final dataset in datasets)
          DropdownMenuItem(
            value: dataset.id,
            child: Text(
              '${dataset.name} (${dataset.datasetKey})',
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      onChanged: onChanged,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Selecione um dataset existente.';
        }
        return null;
      },
    );
  }
}

class QueryDefinitionDatasetReadinessSummary extends ConsumerWidget {
  const QueryDefinitionDatasetReadinessSummary({
    required this.dataset,
    super.key,
  });

  final Dataset? dataset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final dataset = this.dataset;

    if (dataset == null) {
      return const QueryDefinitionSummaryBox(
        icon: Icons.info_outline,
        children: [
          Text('Dataset ainda nao resolvido no contrato carregado.'),
          SizedBox(height: 4),
          Text(
            'A query continua declarativa e nao sera validada contra fonte real.',
          ),
        ],
      );
    }

    final mappings = ref.watch(datasetFieldMappingsProvider(dataset));
    return mappings.when(
      loading: () => QueryDefinitionSummaryBox(
        icon: Icons.hourglass_empty,
        tone: colors.primary,
        children: [
          Text('Carregando De-Para para ${dataset.datasetKey}.'),
        ],
      ),
      error: (error, stackTrace) => QueryDefinitionSummaryBox(
        icon: Icons.warning_amber_outlined,
        tone: colors.error,
        children: const [
          Text('Nao foi possivel carregar mapeamentos deste dataset.'),
          SizedBox(height: 4),
          Text(
            'A mensagem detalhada permanece sanitizada pelo estado da tela.',
          ),
        ],
      ),
      data: (items) {
        final incomplete =
            items.where((item) => item.status != 'active').length;
        return QueryDefinitionSummaryBox(
          icon: incomplete > 0 ? Icons.warning_amber_outlined : Icons.info,
          tone: incomplete > 0 ? colors.error : colors.primary,
          children: [
            Text('Dataset: ${sanitizeDeclarativeText(dataset.name)}'),
            Text('datasetKey: ${sanitizeDeclarativeText(dataset.datasetKey)}'),
            Text('Mapeamentos encontrados: ${items.length}'),
            Text('Mapeamentos incompletos: $incomplete'),
            const SizedBox(height: 4),
            const Text(
              'Dataset/mapeamentos ainda nao foram validados contra fonte real.',
            ),
          ],
        );
      },
    );
  }
}

class QueryDefinitionScopeNotice extends StatelessWidget {
  const QueryDefinitionScopeNotice({super.key});

  @override
  Widget build(BuildContext context) {
    return QueryDefinitionSummaryBox(
      icon: Icons.visibility_outlined,
      tone: Theme.of(context).colorScheme.primary,
      children: const [
        Text('Query declarativa. Preview demonstrativo.'),
        SizedBox(height: 4),
        Text(
          'Execucao real sera fase futura. Sem SQL builder avancado, discovery real, sync ou ingestao.',
        ),
      ],
    );
  }
}

/// Inline notice/summary box aligned with the canonical reference
/// `.demo-notice` (`docs/visual-reference/delfos-app.html`): a tonal-tinted
/// surface with a hairline border and a thicker left accent stripe carrying
/// the tone, plus a leading tonal icon.
class QueryDefinitionSummaryBox extends StatelessWidget {
  const QueryDefinitionSummaryBox({
    required this.icon,
    required this.children,
    this.tone,
    super.key,
  });

  final IconData icon;
  final List<Widget> children;
  final Color? tone;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final effectiveTone = tone ?? colors.onSurfaceVariant;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: effectiveTone.withValues(alpha: DelfosOpacity.hover),
        border: Border.all(color: effectiveTone.withValues(alpha: 0.24)),
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 3, color: effectiveTone),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(DelfosSpacing.sm),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(icon, color: effectiveTone, size: 18),
                    const SizedBox(width: DelfosSpacing.sm),
                    Expanded(
                      child: DefaultTextStyle.merge(
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: colors.onSurface,
                            ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: children,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
