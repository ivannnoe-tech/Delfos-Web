import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import 'catalog_page_header.dart';
import 'catalog_models.dart';

class CatalogPageScaffold extends StatelessWidget {
  const CatalogPageScaffold({
    required this.title,
    required this.description,
    required this.totalLabel,
    required this.totalValue,
    required this.stats,
    required this.onRefresh,
    required this.toolbar,
    required this.content,
    super.key,
  });

  final String title;
  final String description;
  final String totalLabel;
  final int totalValue;
  final List<CatalogStat> stats;
  final VoidCallback onRefresh;
  final Widget toolbar;
  final Widget content;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(DelfosSpacing.lg),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1360),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CatalogPageHeader(
                title: title,
                description: description,
                totalLabel: totalLabel,
                totalValue: totalValue,
                stats: stats,
                onRefresh: onRefresh,
              ),
              const SizedBox(height: DelfosSpacing.md),
              toolbar,
              const SizedBox(height: DelfosSpacing.md),
              content,
            ],
          ),
        ),
      ),
    );
  }
}

class CatalogTwoPaneLayout extends StatelessWidget {
  const CatalogTwoPaneLayout({
    required this.list,
    required this.detail,
    super.key,
  });

  final Widget list;
  final Widget? detail;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final useSidePanel = constraints.maxWidth >= DelfosBreakpoints.tablet;

        if (!useSidePanel) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (detail != null) ...[
                detail!,
                const SizedBox(height: DelfosSpacing.md),
              ],
              list,
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: list),
            const SizedBox(width: DelfosSpacing.md),
            SizedBox(
              width:
                  constraints.maxWidth >= DelfosBreakpoints.desktop ? 430 : 380,
              child: detail ?? const SizedBox.shrink(),
            ),
          ],
        );
      },
    );
  }
}
