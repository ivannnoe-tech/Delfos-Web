part of 'report_definition_form_dialog.dart';

/// Scope/foundation notice aligned with the canonical reference
/// `.demo-notice` (`docs/visual-reference/delfos-app.html`): a tonal-tinted
/// surface with a hairline border and a thicker left accent stripe, plus a
/// leading tonal icon.
class ReportDefinitionScopeNotice extends StatelessWidget {
  const ReportDefinitionScopeNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final tone = colors.primary;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: tone.withValues(alpha: DelfosOpacity.hover),
        border: Border.all(color: tone.withValues(alpha: 0.24)),
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 3, color: tone),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(DelfosSpacing.sm),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.description_outlined, color: tone, size: 18),
                    const SizedBox(width: DelfosSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Relatório declarativo',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: DelfosTypography.titleWeight,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Exportação real será fase futura. PDF/Excel/CSV ainda não são gerados. Query real/runtime real serão fases futuras.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurface,
                            ),
                          ),
                        ],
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
        'dataset': query?.datasetId ?? 'Não resolvido',
        'dashboard': dashboard == null
            ? 'Sem dashboard selecionado'
            : '${dashboard!.name} (${dashboard!.dashboardKey})',
        'widgets': dashboard?.widgetCount ?? 0,
        'runtime': 'Query real/runtime real serão fases futuras',
      },
    );
  }
}

/// Builder section surface aligned with the canonical reference `.card`
/// (`docs/visual-reference/delfos-app.html`: `.card`, `.card-head`,
/// `.card-body`): a hairline-bordered surface, a divided header carrying the
/// section title plus a muted sub line, and a padded body.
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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(DelfosRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: DelfosSpacing.md,
              vertical: DelfosSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: DelfosShellColors.mutedSurface(theme.brightness),
              border: Border(
                bottom: BorderSide(color: colors.outlineVariant),
              ),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(DelfosRadius.md),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: DelfosTypography.titleWeight,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(DelfosSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
        ],
      ),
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
