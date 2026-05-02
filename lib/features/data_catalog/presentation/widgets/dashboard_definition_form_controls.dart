import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';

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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: DelfosTypography.titleWeight,
                    ),
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
        if (description != null) ...[
          const SizedBox(height: DelfosSpacing.xs),
          Text(
            description!,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ],
        const SizedBox(height: DelfosSpacing.sm),
        ...children,
      ],
    );
  }
}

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
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: DelfosSpacing.sm),
      padding: const EdgeInsets.all(DelfosSpacing.sm),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
              IconButton(
                tooltip: 'Remover',
                onPressed: onRemove,
                icon: Icon(
                  Icons.delete_outline,
                  color: colors.error,
                ),
              ),
            ],
          ),
          child,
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
