import 'package:flutter/material.dart';

enum CatalogBadgeTone {
  neutral,
  primary,
  success,
  warning,
  danger,
  info,
}

class CatalogStat {
  const CatalogStat({
    required this.label,
    required this.value,
    this.description,
    this.icon,
    this.tone = CatalogBadgeTone.neutral,
  });

  final String label;
  final String value;
  final String? description;
  final IconData? icon;
  final CatalogBadgeTone tone;
}

class CatalogMetric {
  const CatalogMetric({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;
}

class CatalogFilterOption {
  const CatalogFilterOption({
    required this.value,
    required this.label,
    this.count,
  });

  final String value;
  final String label;
  final int? count;
}

class CatalogDetailSection {
  const CatalogDetailSection({
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;
}

class CatalogTableColumn {
  const CatalogTableColumn(this.label);

  final String label;
}
