import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/security/sensitive_values.dart';
import '../../../../core/theme/tokens.dart';
import '../../application/query_definition_readiness_provider.dart';
import '../../domain/query_definition.dart';

class DashboardDefinitionQuerySelector extends StatelessWidget {
  const DashboardDefinitionQuerySelector({
    required this.queries,
    required this.selectedQueryDefinitionId,
    required this.onChanged,
    super.key,
  });

  final List<QueryDefinition> queries;
  final String? selectedQueryDefinitionId;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final selected = selectedQueryDefinitionId?.trim();
    final hasSelected = selected != null &&
        selected.isNotEmpty &&
        queries.any((query) => query.id == selected);

    return DropdownButtonFormField<String>(
      initialValue: selected == null || selected.isEmpty ? '' : selected,
      isExpanded: true,
      decoration: const InputDecoration(
        labelText: 'Query definition',
        helperText: 'Opcional no contrato do widget.',
      ),
      items: [
        const DropdownMenuItem(
          value: '',
          child: Text('Sem queryDefinitionId'),
        ),
        if (selected != null && selected.isNotEmpty && !hasSelected)
          DropdownMenuItem(
            value: selected,
            child: Text(
              'Query nao resolvida: ${sanitizeDeclarativeText(selected)}',
              overflow: TextOverflow.ellipsis,
            ),
          ),
        for (final query in queries)
          DropdownMenuItem(
            value: query.id,
            child: Text(
              '${query.name} (${query.queryKey})',
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      onChanged: onChanged,
    );
  }
}

class DashboardDefinitionWidgetQuerySummary extends ConsumerWidget {
  const DashboardDefinitionWidgetQuerySummary({
    required this.queries,
    required this.queryDefinitionId,
    super.key,
  });

  final List<QueryDefinition> queries;
  final String? queryDefinitionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = queryDefinitionId?.trim();
    if (id == null || id.isEmpty) {
      return const DashboardDefinitionSummaryBox(
        icon: Icons.info_outline,
        children: [
          Text('Widget sem queryDefinitionId.'),
          SizedBox(height: 4),
          Text(
            'O contrato permite widget declarativo sem query. A UI nao infere relacao por nome, tipo ou metadata.',
          ),
        ],
      );
    }

    final query = _findQuery(id);
    if (query == null) {
      return DashboardDefinitionSummaryBox(
        icon: Icons.warning_amber_outlined,
        tone: Theme.of(context).colorScheme.error,
        children: [
          Text(
            'Query definition nao resolvida: ${sanitizeDeclarativeText(id)}',
          ),
          const SizedBox(height: 4),
          const Text(
            'A referencia sera mantida como declarativa, sem validar execucao real.',
          ),
        ],
      );
    }

    final readiness =
        ref.watch(queryDefinitionReadinessProvider(query.datasetId));
    return readiness.when(
      loading: () => DashboardDefinitionSummaryBox(
        icon: Icons.hourglass_empty,
        tone: Theme.of(context).colorScheme.primary,
        children: [
          Text(
            'Carregando prontidao de ${sanitizeDeclarativeText(query.name)}.',
          ),
        ],
      ),
      error: (error, stackTrace) => DashboardDefinitionSummaryBox(
        icon: Icons.warning_amber_outlined,
        tone: Theme.of(context).colorScheme.error,
        children: const [
          Text('Nao foi possivel carregar dataset/mapeamentos desta query.'),
          SizedBox(height: 4),
          Text(
            'A mensagem detalhada permanece sanitizada pelo estado da tela.',
          ),
        ],
      ),
      data: (state) {
        final dataset = state.dataset;
        return DashboardDefinitionSummaryBox(
          icon: state.hasIncompleteMappings
              ? Icons.warning_amber_outlined
              : Icons.info,
          tone: state.hasIncompleteMappings
              ? Theme.of(context).colorScheme.error
              : Theme.of(context).colorScheme.primary,
          children: [
            Text('Query: ${sanitizeDeclarativeText(query.name)}'),
            Text('Query key: ${sanitizeDeclarativeText(query.queryKey)}'),
            Text(
              'Dataset: ${dataset == null ? 'Nao resolvido' : sanitizeDeclarativeText(dataset.name)}',
            ),
            Text(
              'datasetKey: ${dataset == null ? 'Nao disponivel' : sanitizeDeclarativeText(dataset.datasetKey)}',
            ),
            Text('Mapeamentos encontrados: ${state.mappings.length}'),
            Text('Mapeamentos incompletos: ${state.incompleteMappingCount}'),
            const SizedBox(height: 4),
            const Text(
              'Nao ha execucao real. Queries/datasets/mapeamentos ainda nao foram validados contra fonte real.',
            ),
          ],
        );
      },
    );
  }

  QueryDefinition? _findQuery(String id) {
    for (final query in queries) {
      if (query.id == id) {
        return query;
      }
    }
    return null;
  }
}

class DashboardDefinitionScopeNotice extends StatelessWidget {
  const DashboardDefinitionScopeNotice({super.key});

  @override
  Widget build(BuildContext context) {
    return DashboardDefinitionSummaryBox(
      icon: Icons.dashboard_customize_outlined,
      tone: Theme.of(context).colorScheme.primary,
      children: const [
        Text('Dashboard declarativo. Preview demonstrativo.'),
        SizedBox(height: 4),
        Text(
          'Runtime real sera fase futura. Sem drag-and-drop avancado, execucao real, discovery, sync ou ingestao.',
        ),
      ],
    );
  }
}

/// Inline notice/summary box aligned with the canonical reference
/// `.demo-notice` (`docs/visual-reference/delfos-app.html`): a tonal-tinted
/// surface with a hairline border and a thicker left accent stripe carrying
/// the tone, plus a leading tonal icon.
class DashboardDefinitionSummaryBox extends StatelessWidget {
  const DashboardDefinitionSummaryBox({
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
