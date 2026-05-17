import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';

class DelfosPagination extends StatelessWidget {
  const DelfosPagination({
    super.key,
    required this.currentPage,
    required this.totalItems,
    required this.pageSize,
    required this.onPageChanged,
    this.onPageSizeChanged,
    this.pageSizeOptions = const [10, 20, 50],
  });

  final int currentPage;
  final int totalItems;
  final int pageSize;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<int>? onPageSizeChanged;
  final List<int> pageSizeOptions;

  int get _totalPages => (totalItems / pageSize).ceil();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final totalPages = _totalPages;
    if (totalPages <= 0) return const SizedBox.shrink();

    final start = ((currentPage - 1) * pageSize) + 1;
    final end = math.min(currentPage * pageSize, totalItems);

    return Row(
      children: [
        Text(
          'Exibindo $start–$end de $totalItems',
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        if (onPageSizeChanged != null) ...[
          const SizedBox(width: DelfosSpacing.sm),
          _PageSizeSelector(
            pageSize: pageSize,
            options: pageSizeOptions,
            onChanged: onPageSizeChanged!,
            colors: colors,
            textTheme: theme.textTheme,
          ),
        ],
        const Spacer(),
        _PageButton(
          enabled: currentPage > 1,
          selected: false,
          colors: colors,
          onTap: () => onPageChanged(currentPage - 1),
          child: const Icon(Icons.chevron_left, size: DelfosIconSizes.sm),
        ),
        const SizedBox(width: DelfosSpacing.xxs),
        ..._buildPageButtons(totalPages, colors, theme.textTheme),
        const SizedBox(width: DelfosSpacing.xxs),
        _PageButton(
          enabled: currentPage < totalPages,
          selected: false,
          colors: colors,
          onTap: () => onPageChanged(currentPage + 1),
          child: const Icon(Icons.chevron_right, size: DelfosIconSizes.sm),
        ),
      ],
    );
  }

  List<Widget> _buildPageButtons(
    int totalPages,
    ColorScheme colors,
    TextTheme textTheme,
  ) {
    final pages = _visiblePages(totalPages);
    final widgets = <Widget>[];

    for (var i = 0; i < pages.length; i++) {
      final page = pages[i];

      if (i > 0 && page - pages[i - 1] > 1) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Text(
              '…',
              style: textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
        );
      }

      widgets.add(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 1),
          child: _PageButton(
            enabled: true,
            selected: page == currentPage,
            colors: colors,
            onTap: () => onPageChanged(page),
            child: Text(
              '$page',
              style: textTheme.labelSmall?.copyWith(
                fontWeight: DelfosTypography.labelWeight,
                color: page == currentPage
                    ? Colors.white
                    : colors.onSurface,
              ),
            ),
          ),
        ),
      );
    }

    return widgets;
  }

  List<int> _visiblePages(int totalPages) {
    if (totalPages <= 5) {
      return List.generate(totalPages, (i) => i + 1);
    }

    final pages = <int>{1, totalPages};

    final rangeStart = math.max(2, currentPage - 1);
    final rangeEnd = math.min(totalPages - 1, currentPage + 1);
    for (var i = rangeStart; i <= rangeEnd; i++) {
      pages.add(i);
    }

    final sorted = pages.toList()..sort();
    return sorted;
  }
}

class _PageButton extends StatefulWidget {
  const _PageButton({
    required this.child,
    required this.enabled,
    required this.selected,
    required this.colors,
    required this.onTap,
  });

  final Widget child;
  final bool enabled;
  final bool selected;
  final ColorScheme colors;
  final VoidCallback onTap;

  @override
  State<_PageButton> createState() => _PageButtonState();
}

class _PageButtonState extends State<_PageButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final bg = widget.selected
        ? widget.colors.primary
        : _hovered
            ? widget.colors.primary.withValues(alpha: DelfosOpacity.hover)
            : Colors.transparent;

    final borderColor = widget.selected
        ? widget.colors.primary
        : widget.colors.outlineVariant;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: widget.enabled
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      child: GestureDetector(
        onTap: widget.enabled ? widget.onTap : null,
        child: Opacity(
          opacity: widget.enabled ? 1.0 : DelfosOpacity.disabled,
          child: AnimatedContainer(
            duration: DelfosDurations.fast,
            curve: DelfosCurves.defaultCurve,
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: bg,
              border: Border.all(color: borderColor),
              borderRadius: BorderRadius.circular(DelfosRadius.sm),
            ),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

class _PageSizeSelector extends StatelessWidget {
  const _PageSizeSelector({
    required this.pageSize,
    required this.options,
    required this.onChanged,
    required this.colors,
    required this.textTheme,
  });

  final int pageSize;
  final List<int> options;
  final ValueChanged<int> onChanged;
  final ColorScheme colors;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'por página:',
          style: textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: DelfosSpacing.xxs),
        PopupMenuButton<int>(
          initialValue: pageSize,
          onSelected: onChanged,
          tooltip: 'Itens por página',
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: DelfosSpacing.xs,
              vertical: DelfosSpacing.xxs,
            ),
            decoration: BoxDecoration(
              border: Border.all(color: colors.outlineVariant),
              borderRadius: BorderRadius.circular(DelfosRadius.sm),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$pageSize',
                  style: textTheme.labelSmall?.copyWith(
                    fontWeight: DelfosTypography.labelWeight,
                  ),
                ),
                const SizedBox(width: 2),
                Icon(
                  Icons.expand_more,
                  size: DelfosIconSizes.xs,
                  color: colors.onSurfaceVariant,
                ),
              ],
            ),
          ),
          itemBuilder: (_) => [
            for (final size in options)
              PopupMenuItem(
                value: size,
                child: Text('$size'),
              ),
          ],
        ),
      ],
    );
  }
}
