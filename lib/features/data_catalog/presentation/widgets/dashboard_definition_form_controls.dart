import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';

/// Builder section surface aligned with the canonical reference `.card`
/// (`docs/visual-reference/delfos-app.html`: `.card`, `.card-head`,
/// `.card-actions`, `.card-body`): a hairline-bordered surface, a divided
/// header carrying the section title, an optional sub line and a trailing
/// action, and a padded body.
class DashboardDefinitionFormBlock extends StatelessWidget {
  const DashboardDefinitionFormBlock({
    required this.title,
    required this.children,
    this.description,
    this.trailing,
    super.key,
  });

  final String title;
  final String? description;
  final Widget? trailing;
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
            padding: const EdgeInsets.fromLTRB(
              DelfosSpacing.md,
              DelfosSpacing.sm,
              DelfosSpacing.sm,
              DelfosSpacing.sm,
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
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: DelfosTypography.titleWeight,
                        ),
                      ),
                      if (description != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          description!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: DelfosSpacing.sm),
                  trailing!,
                ],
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

/// Repeatable editor item (section/widget) of a builder list. Mirrors the
/// canonical reference `.builder-slot.has-items` (`docs/visual-reference/
/// delfos-app.html`): a solid hairline-bordered surface with a compact
/// header carrying the item label and a distinct destructive remove action.
class DashboardDefinitionEditorCard extends StatelessWidget {
  const DashboardDefinitionEditorCard({
    required this.title,
    required this.child,
    required this.onRemove,
    super.key,
  });

  final String title;
  final Widget child;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: DelfosSpacing.sm),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              DelfosSpacing.sm,
              DelfosSpacing.xxs,
              DelfosSpacing.xxs,
              DelfosSpacing.xxs,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title.toUpperCase(),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontWeight: DelfosTypography.labelWeight,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Remover',
                  onPressed: onRemove,
                  iconSize: 18,
                  visualDensity: VisualDensity.compact,
                  icon: Icon(Icons.delete_outline, color: colors.error),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: colors.outlineVariant),
          Padding(
            padding: const EdgeInsets.all(DelfosSpacing.sm),
            child: child,
          ),
        ],
      ),
    );
  }
}

class DashboardDefinitionJsonField extends StatelessWidget {
  const DashboardDefinitionJsonField({
    required this.controller,
    required this.label,
    required this.helper,
    required this.validator,
    super.key,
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

class DashboardDefinitionSelectField extends StatelessWidget {
  const DashboardDefinitionSelectField({
    required this.label,
    required this.value,
    required this.values,
    required this.onChanged,
    super.key,
  });

  final String label;
  final String value;
  final List<String> values;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      isExpanded: true,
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

class DashboardDefinitionNullableSelectField extends StatelessWidget {
  const DashboardDefinitionNullableSelectField({
    required this.label,
    required this.value,
    required this.values,
    required this.onChanged,
    super.key,
  });

  final String label;
  final String? value;
  final List<String> values;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: [
        const DropdownMenuItem(value: '', child: Text('Nao informado')),
        for (final item in values)
          DropdownMenuItem(value: item, child: Text(item)),
      ],
      onChanged: (value) {
        onChanged(value == null || value.trim().isEmpty ? null : value);
      },
    );
  }
}
