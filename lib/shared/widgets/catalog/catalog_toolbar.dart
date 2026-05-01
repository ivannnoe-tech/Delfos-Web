import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import 'catalog_search_field.dart';

class CatalogToolbar extends StatelessWidget {
  const CatalogToolbar({
    required this.searchController,
    required this.onSearchChanged,
    required this.searchHint,
    required this.filters,
    this.resultLabel,
    super.key,
  });

  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final String searchHint;
  final List<Widget> filters;
  final String? resultLabel;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final width = MediaQuery.sizeOf(context).width;
    final padding =
        width < DelfosBreakpoints.mobile ? DelfosSpacing.sm : DelfosSpacing.md;

    return Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(DelfosRadius.md),
        boxShadow:
            colors.brightness == Brightness.light ? DelfosShadows.subtle : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final narrow = constraints.maxWidth < DelfosBreakpoints.tablet;
              final search = ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: narrow ? constraints.maxWidth : 520,
                ),
                child: CatalogSearchField(
                  controller: searchController,
                  onChanged: onSearchChanged,
                  hintText: searchHint,
                ),
              );

              if (narrow) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    search,
                    if (resultLabel != null) ...[
                      const SizedBox(height: DelfosSpacing.sm),
                      _ResultLabel(label: resultLabel!),
                    ],
                  ],
                );
              }

              return Row(
                children: [
                  Flexible(child: search),
                  const Spacer(),
                  if (resultLabel != null)
                    Flexible(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: _ResultLabel(label: resultLabel!),
                      ),
                    ),
                ],
              );
            },
          ),
          if (filters.isNotEmpty) ...[
            const SizedBox(height: DelfosSpacing.md),
            LayoutBuilder(
              builder: (context, constraints) {
                final oneColumn =
                    constraints.maxWidth < DelfosBreakpoints.mobile;
                final itemWidth = oneColumn
                    ? constraints.maxWidth
                    : (constraints.maxWidth / 2).clamp(260, 360).toDouble();

                return Wrap(
                  spacing: DelfosSpacing.lg,
                  runSpacing: DelfosSpacing.md,
                  crossAxisAlignment: WrapCrossAlignment.start,
                  children: [
                    for (final filter in filters)
                      SizedBox(
                        width: itemWidth,
                        child: filter,
                      ),
                  ],
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _ResultLabel extends StatelessWidget {
  const _ResultLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.end,
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
    );
  }
}
