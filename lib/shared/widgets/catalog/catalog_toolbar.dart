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

    return Container(
      padding: const EdgeInsets.all(DelfosSpacing.md),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(DelfosRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final narrow = constraints.maxWidth < DelfosBreakpoints.tablet;
              final search = ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: narrow ? constraints.maxWidth : 420,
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
                  search,
                  const Spacer(),
                  if (resultLabel != null) _ResultLabel(label: resultLabel!),
                ],
              );
            },
          ),
          if (filters.isNotEmpty) ...[
            const SizedBox(height: DelfosSpacing.md),
            Wrap(
              spacing: DelfosSpacing.lg,
              runSpacing: DelfosSpacing.md,
              crossAxisAlignment: WrapCrossAlignment.start,
              children: filters,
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
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
    );
  }
}
