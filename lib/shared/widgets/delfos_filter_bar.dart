import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';

class DelfosFilterConfig {
  const DelfosFilterConfig({
    required this.key,
    required this.label,
    required this.options,
    this.multiSelect = false,
  });

  final String key;
  final String label;
  final List<String> options;
  final bool multiSelect;
}

class DelfosFilterBar extends StatelessWidget {
  const DelfosFilterBar({
    super.key,
    this.searchController,
    this.searchHint,
    required this.filters,
    required this.activeFilters,
    required this.onFilterChanged,
    this.onSearchChanged,
  });

  final TextEditingController? searchController;
  final String? searchHint;
  final List<DelfosFilterConfig> filters;
  final Map<String, List<String>> activeFilters;
  final void Function(String key, List<String> values) onFilterChanged;
  final ValueChanged<String>? onSearchChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: DelfosSpacing.xs,
      runSpacing: DelfosSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (searchController != null)
          SizedBox(
            width: 240,
            child: _InlineSearchField(
              controller: searchController!,
              hint: searchHint ?? 'Buscar...',
              onChanged: onSearchChanged,
            ),
          ),
        for (final filter in filters)
          ..._buildFilterChips(context, filter),
      ],
    );
  }

  List<Widget> _buildFilterChips(
    BuildContext context,
    DelfosFilterConfig filter,
  ) {
    final active = activeFilters[filter.key] ?? [];
    final widgets = <Widget>[];

    for (final value in active) {
      widgets.add(
        _ActiveChip(
          label: value,
          onRemove: () {
            final updated = List<String>.from(active)..remove(value);
            onFilterChanged(filter.key, updated);
          },
        ),
      );
    }

    widgets.add(
      _InactiveChip(
        label: filter.label,
        options: filter.options,
        activeValues: active,
        multiSelect: filter.multiSelect,
        onSelected: (selected) => onFilterChanged(filter.key, selected),
      ),
    );

    return widgets;
  }
}

class _InlineSearchField extends StatefulWidget {
  const _InlineSearchField({
    required this.controller,
    required this.hint,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onChanged;

  @override
  State<_InlineSearchField> createState() => _InlineSearchFieldState();
}

class _InlineSearchFieldState extends State<_InlineSearchField> {
  final _focusNode = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      if (_focused != _focusNode.hasFocus) {
        setState(() => _focused = _focusNode.hasFocus);
      }
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final muted = DelfosShellColors.mutedSurface(theme.brightness);

    return AnimatedContainer(
      duration: DelfosDurations.fast,
      height: 36,
      decoration: BoxDecoration(
        color: _focused ? colors.surface : muted,
        border: Border.all(color: _focused ? colors.primary : Colors.transparent),
        borderRadius: BorderRadius.circular(999),
      ),
      padding: const EdgeInsets.symmetric(horizontal: DelfosSpacing.sm),
      child: Row(
        children: [
          Icon(Icons.search, size: 18, color: colors.onSurfaceVariant),
          const SizedBox(width: DelfosSpacing.xs),
          Expanded(
            child: TextField(
              controller: widget.controller,
              focusNode: _focusNode,
              onChanged: (v) { widget.onChanged?.call(v); setState(() {}); },
              textInputAction: TextInputAction.search,
              style: theme.textTheme.bodyMedium,
              decoration: InputDecoration(
                hintText: widget.hint,
                hintStyle: theme.textTheme.bodyMedium?.copyWith(color: colors.outline),
                isDense: true, filled: false,
                border: InputBorder.none, enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none, contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          if (widget.controller.text.isNotEmpty)
            Tooltip(
              message: 'Limpar busca',
              child: InkResponse(
                radius: 16,
                onTap: () { widget.controller.clear(); widget.onChanged?.call(''); setState(() {}); },
                child: Icon(Icons.close, size: 16, color: colors.onSurfaceVariant),
              ),
            ),
        ],
      ),
    );
  }
}

class _ActiveChip extends StatelessWidget {
  const _ActiveChip({required this.label, required this.onRemove});

  final String label;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final dark = colors.brightness == Brightness.dark;
    final surface =
        dark ? DelfosColors.primary50Dark : DelfosColors.primary50;

    return Container(
      height: 32,
      padding: const EdgeInsets.only(left: DelfosSpacing.sm, right: DelfosSpacing.xxs),
      decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: colors.primary,
              fontWeight: DelfosTypography.labelWeight,
            ),
          ),
          const SizedBox(width: DelfosSpacing.xxs),
          Tooltip(
            message: 'Remover filtro $label',
            child: InkResponse(
              radius: 14, onTap: onRemove,
              child: Icon(Icons.close, size: DelfosIconSizes.xs, color: colors.primary),
            ),
          ),
        ],
      ),
    );
  }
}

class _InactiveChip extends StatelessWidget {
  const _InactiveChip({
    required this.label,
    required this.options,
    required this.activeValues,
    required this.multiSelect,
    required this.onSelected,
  });

  final String label;
  final List<String> options;
  final List<String> activeValues;
  final bool multiSelect;
  final ValueChanged<List<String>> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return PopupMenuButton<String>(
      tooltip: label,
      onSelected: (value) {
        if (multiSelect) {
          final updated = List<String>.from(activeValues);
          if (updated.contains(value)) {
            updated.remove(value);
          } else {
            updated.add(value);
          }
          onSelected(updated);
        } else {
          onSelected([value]);
        }
      },
      itemBuilder: (_) => [
        for (final option in options)
          CheckedPopupMenuItem(
            value: option,
            checked: activeValues.contains(option),
            child: Text(option),
          ),
      ],
      child: Container(
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: DelfosSpacing.sm),
        decoration: BoxDecoration(
          border: Border.all(color: colors.outlineVariant),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                color: colors.onSurface,
              ),
            ),
            const SizedBox(width: DelfosSpacing.xxs),
            Icon(Icons.expand_more, size: DelfosIconSizes.xs, color: colors.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}
