import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../states/premium_empty_state.dart';

class CatalogEntityList extends StatelessWidget {
  const CatalogEntityList({
    required this.children,
    required this.emptyTitle,
    required this.emptyDescription,
    this.maxColumns = 1,
    this.minCardWidth = 520,
    this.isFiltered = false,
    this.onClearFilters,
    this.activeFiltersLabel,
    this.emptyIcon = Icons.inbox_outlined,
    this.emptyActions = const [],
    this.emptyFootnote,
    super.key,
  });

  final List<Widget> children;
  final String emptyTitle;
  final String emptyDescription;
  final int maxColumns;
  final double minCardWidth;

  /// True when the underlying list has data but the active search/filters
  /// removed every item. Drives the filtered-empty experience.
  final bool isFiltered;

  /// Clears the active filters — required for the filtered-empty action.
  final VoidCallback? onClearFilters;

  /// Human-readable summary of the active filters.
  final String? activeFiltersLabel;

  /// Icon for the genuinely-empty (no data) premium state.
  final IconData emptyIcon;

  /// Optional actions for the genuinely-empty premium state.
  final List<PremiumStateAction> emptyActions;

  /// Optional declarative/phase-safe footnote for the empty state.
  final Widget? emptyFootnote;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) {
      return ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 360),
        child: isFiltered && onClearFilters != null
            ? FilteredEmptyState(
                onClearFilters: onClearFilters!,
                title: emptyTitle,
                description: emptyDescription,
                activeFiltersLabel: activeFiltersLabel,
              )
            : PremiumEmptyState(
                title: emptyTitle,
                description: emptyDescription,
                icon: emptyIcon,
                actions: emptyActions,
                footnote: emptyFootnote,
              ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = _columnCount(constraints.maxWidth);

        if (columns == 1) {
          return Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                _StaggeredItem(
                  index: i,
                  child: children[i],
                ),
                if (i < children.length - 1)
                  const SizedBox(height: DelfosSpacing.sm),
              ],
            ],
          );
        }

        final cardWidth =
            (constraints.maxWidth - (DelfosSpacing.sm * (columns - 1))) /
                columns;

        return Wrap(
          spacing: DelfosSpacing.sm,
          runSpacing: DelfosSpacing.sm,
          children: [
            for (var i = 0; i < children.length; i++)
              SizedBox(
                width: cardWidth,
                child: _StaggeredItem(
                  index: i,
                  child: children[i],
                ),
              ),
          ],
        );
      },
    );
  }

  int _columnCount(double width) {
    if (maxColumns <= 1 || width < minCardWidth * 2) {
      return 1;
    }

    final byWidth = (width / minCardWidth).floor();
    return byWidth.clamp(1, maxColumns).toInt();
  }
}

/// Per-item staggered fade + slide-up animation. The delay is capped at
/// index 10 so long lists do not keep animating indefinitely.
class _StaggeredItem extends StatefulWidget {
  const _StaggeredItem({required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  State<_StaggeredItem> createState() => _StaggeredItemState();
}

class _StaggeredItemState extends State<_StaggeredItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    final cappedIndex = widget.index.clamp(0, 10);
    _controller = AnimationController(
      vsync: this,
      duration: DelfosDurations.normal,
    );
    final curved = CurvedAnimation(
      parent: _controller,
      curve: DelfosCurves.defaultCurve,
    );
    _opacity = Tween(begin: 0.0, end: 1.0).animate(curved);
    _slide = Tween(
      begin: const Offset(0, 0.05),
      end: Offset.zero,
    ).animate(curved);

    Future.delayed(Duration(milliseconds: 30 * cappedIndex), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(
        position: _slide,
        child: widget.child,
      ),
    );
  }
}
