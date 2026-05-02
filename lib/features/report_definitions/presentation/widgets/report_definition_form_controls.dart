part of 'report_definition_form_dialog.dart';

class ReportDefinitionScopeNotice extends StatelessWidget {
  const ReportDefinitionScopeNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.primaryContainer.withValues(alpha: 0.32),
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(DelfosSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Relatorio declarativo',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: DelfosTypography.titleWeight,
                  ),
            ),
            const SizedBox(height: DelfosSpacing.xs),
            Text(
              'Exportacao real sera fase futura. PDF/Excel/CSV ainda nao sao gerados. Query real/runtime real serao fases futuras.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DeclarativeSourceSummary extends StatelessWidget {
  const _DeclarativeSourceSummary({
    required this.query,
    required this.dashboard,
  });

  final QueryDefinition? query;
  final DashboardDefinition? dashboard;

  @override
  Widget build(BuildContext context) {
    return CatalogMetadataBlock(
      values: {
        'query': query == null
            ? 'Sem query selecionada'
            : '${query!.name} (${query!.queryKey})',
        'dataset': query?.datasetId ?? 'Nao resolvido',
        'dashboard': dashboard == null
            ? 'Sem dashboard selecionado'
            : '${dashboard!.name} (${dashboard!.dashboardKey})',
        'widgets': dashboard?.widgetCount ?? 0,
        'runtime': 'Query real/runtime real serao fases futuras',
      },
    );
  }
}

class _FormBlock extends StatelessWidget {
  const _FormBlock({
    required this.title,
    required this.description,
    required this.children,
  });

  final String title;
  final String description;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: DelfosTypography.titleWeight,
              ),
        ),
        const SizedBox(height: DelfosSpacing.xs),
        Text(
          description,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
        ),
        const SizedBox(height: DelfosSpacing.sm),
        ...children,
      ],
    );
  }
}

class _JsonField extends StatelessWidget {
  const _JsonField({
    required this.controller,
    required this.label,
    required this.helper,
    required this.validator,
  });

  final TextEditingController controller;
  final String label;
  final String helper;
  final FormFieldValidator<String> validator;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: DelfosSpacing.sm),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(labelText: label, helperText: helper),
        maxLines: 4,
        validator: validator,
      ),
    );
  }
}

class _SelectField extends StatelessWidget {
  const _SelectField({
    required this.label,
    required this.value,
    required this.values,
    required this.onChanged,
  });

  final String label;
  final String value;
  final List<String> values;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      decoration: InputDecoration(labelText: label),
      items: [
        for (final item in values)
          DropdownMenuItem(value: item, child: Text(item)),
      ],
      onChanged: (value) {
        if (value != null) {
          onChanged(value);
        }
      },
    );
  }
}

class _NullableSelectField extends StatelessWidget {
  const _NullableSelectField({
    required this.label,
    required this.value,
    required this.values,
    required this.onChanged,
  });

  final String label;
  final String? value;
  final List<String> values;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: value ?? '',
      decoration: InputDecoration(labelText: label),
      items: [
        const DropdownMenuItem(value: '', child: Text('Sem valor')),
        for (final item in values)
          DropdownMenuItem(value: item, child: Text(item)),
      ],
      onChanged: (value) =>
          onChanged(value?.trim().isEmpty ?? true ? null : value),
    );
  }
}

class _NullableReferenceField extends StatelessWidget {
  const _NullableReferenceField({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final String? value;
  final List<_ReferenceOption> items;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: value ?? '',
      decoration: InputDecoration(labelText: label),
      items: [
        const DropdownMenuItem(value: '', child: Text('Nenhuma referencia')),
        for (final item in items)
          DropdownMenuItem(value: item.value, child: Text(item.label)),
      ],
      onChanged: (value) =>
          onChanged(value?.trim().isEmpty ?? true ? null : value),
    );
  }
}

class _ReferenceOption {
  const _ReferenceOption({required this.value, required this.label});

  final String value;
  final String label;
}
