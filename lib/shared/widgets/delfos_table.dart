import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';

class DelfosTableColumn {
  const DelfosTableColumn({
    required this.label,
    this.flex = 1,
    this.alignment = Alignment.centerLeft,
    this.sortable = false,
  });

  final String label;
  final int flex;
  final Alignment alignment;
  final bool sortable;
}

class DelfosTableRow {
  const DelfosTableRow({required this.cells, this.onTap});

  final List<Widget> cells;
  final VoidCallback? onTap;
}

class DelfosTable extends StatelessWidget {
  const DelfosTable({
    super.key,
    required this.columns,
    required this.rows,
    this.onSort,
    this.sortColumnIndex,
    this.sortAscending = true,
    this.emptyState,
  });

  final List<DelfosTableColumn> columns;
  final List<DelfosTableRow> rows;
  final void Function(int columnIndex, bool ascending)? onSort;
  final int? sortColumnIndex;
  final bool sortAscending;
  final Widget? emptyState;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final muted = DelfosShellColors.mutedSurface(theme.brightness);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: IntrinsicWidth(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _HeaderRow(
              columns: columns,
              onSort: onSort,
              sortColumnIndex: sortColumnIndex,
              sortAscending: sortAscending,
              mutedBackground: muted,
              colors: colors,
              textTheme: theme.textTheme,
            ),
            if (rows.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: DelfosSpacing.xl,
                ),
                child: emptyState ??
                    Text(
                      'Nenhum item',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
              )
            else
              ...rows.map(
                (row) => _BodyRow(
                  columns: columns,
                  row: row,
                  colors: colors,
                  textTheme: theme.textTheme,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _HeaderRow extends StatelessWidget {
  const _HeaderRow({
    required this.columns,
    required this.onSort,
    required this.sortColumnIndex,
    required this.sortAscending,
    required this.mutedBackground,
    required this.colors,
    required this.textTheme,
  });

  final List<DelfosTableColumn> columns;
  final void Function(int, bool)? onSort;
  final int? sortColumnIndex;
  final bool sortAscending;
  final Color mutedBackground;
  final ColorScheme colors;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: mutedBackground,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(DelfosRadius.md),
        ),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: DelfosSpacing.md,
        vertical: DelfosSpacing.sm,
      ),
      child: Row(
        children: [
          for (var i = 0; i < columns.length; i++) ...[
            if (i > 0) const SizedBox(width: DelfosSpacing.xs),
            Expanded(
              flex: columns[i].flex,
              child: _HeaderCell(
                column: columns[i],
                index: i,
                isSorted: sortColumnIndex == i,
                ascending: sortAscending,
                onSort: onSort,
                colors: colors,
                textTheme: textTheme,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  const _HeaderCell({
    required this.column,
    required this.index,
    required this.isSorted,
    required this.ascending,
    required this.onSort,
    required this.colors,
    required this.textTheme,
  });

  final DelfosTableColumn column;
  final int index;
  final bool isSorted;
  final bool ascending;
  final void Function(int, bool)? onSort;
  final ColorScheme colors;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    final label = Text(
      column.label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: textTheme.labelMedium?.copyWith(
        fontWeight: DelfosTypography.labelWeight,
        color: colors.onSurfaceVariant,
      ),
    );

    if (!column.sortable || onSort == null) {
      return Align(alignment: column.alignment, child: label);
    }

    return InkWell(
      onTap: () => onSort!(index, isSorted ? !ascending : true),
      borderRadius: BorderRadius.circular(DelfosRadius.xs),
      child: Align(
        alignment: column.alignment,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            label,
            const SizedBox(width: DelfosSpacing.xxs),
            Icon(
              isSorted
                  ? (ascending
                      ? Icons.arrow_upward
                      : Icons.arrow_downward)
                  : Icons.unfold_more,
              size: DelfosIconSizes.xs,
              color: isSorted
                  ? colors.primary
                  : colors.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _BodyRow extends StatefulWidget {
  const _BodyRow({
    required this.columns,
    required this.row,
    required this.colors,
    required this.textTheme,
  });

  final List<DelfosTableColumn> columns;
  final DelfosTableRow row;
  final ColorScheme colors;
  final TextTheme textTheme;

  @override
  State<_BodyRow> createState() => _BodyRowState();
}

class _BodyRowState extends State<_BodyRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final hoverColor =
        widget.colors.primary.withValues(alpha: DelfosOpacity.hover);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: widget.row.onTap != null
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      child: GestureDetector(
        onTap: widget.row.onTap,
        child: AnimatedContainer(
          duration: DelfosDurations.fast,
          curve: DelfosCurves.defaultCurve,
          decoration: BoxDecoration(
            color: _hovered ? hoverColor : Colors.transparent,
            border: Border(
              bottom: BorderSide(
                color: widget.colors.outlineVariant,
                width: 0.5,
              ),
            ),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: DelfosSpacing.md,
            vertical: DelfosSpacing.sm,
          ),
          child: Row(
            children: [
              for (var i = 0; i < widget.columns.length; i++) ...[
                if (i > 0) const SizedBox(width: DelfosSpacing.xs),
                Expanded(
                  flex: widget.columns[i].flex,
                  child: Align(
                    alignment: widget.columns[i].alignment,
                    child: i < widget.row.cells.length
                        ? widget.row.cells[i]
                        : const SizedBox.shrink(),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
