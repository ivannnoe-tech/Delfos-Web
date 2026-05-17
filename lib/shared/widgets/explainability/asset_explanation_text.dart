import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';

// ---------------------------------------------------------------------------
// Widget
// ---------------------------------------------------------------------------

/// Deterministic text summary of an asset — no AI, just template-based
/// generation from metadata via static factory methods.
class AssetExplanationText extends StatelessWidget {
  const AssetExplanationText({
    required this.text,
    this.compact = false,
    super.key,
  });

  final String text;
  final bool compact;

  // -------------------------------------------------------------------------
  // Static factories — generate the text string
  // -------------------------------------------------------------------------

  static String forDataset({
    required String name,
    required String status,
    required int fieldCount,
    required List<String> tags,
    String? description,
    String? sourceType,
    String? connectionId,
    int fieldMappingCount = 0,
    int queryCount = 0,
  }) {
    final parts = <String>[];
    parts.add('$name é um dataset ${_statusLabel(status)}');
    if (sourceType != null) parts.add('do tipo $sourceType');
    parts.add('com $fieldCount campos declarados.');

    if (fieldMappingCount > 0) {
      parts.add('Possui $fieldMappingCount mapeamentos de campo.');
    }
    if (queryCount > 0) {
      parts.add('Usado em $queryCount consultas.');
    } else {
      parts.add('Ainda não utilizado em consultas.');
    }
    if (description != null && description.isNotEmpty) {
      parts.add('Possui descrição documentada.');
    } else {
      parts.add('Sem descrição — recomendado documentar.');
    }
    if (connectionId != null) {
      parts.add('Conexão configurada.');
    }
    return parts.join(' ');
  }

  static String forQuery({
    required String name,
    required String status,
    required int metricCount,
    required int dimensionCount,
    required int filterCount,
    String? datasetName,
    String? description,
    int dashboardCount = 0,
    int reportCount = 0,
  }) {
    final parts = <String>[];
    parts.add('$name é uma consulta ${_statusLabel(status)}');
    parts.add(
      'com $metricCount métricas, $dimensionCount dimensões e $filterCount filtros.',
    );
    if (datasetName != null) {
      parts.add('Vinculada ao dataset $datasetName.');
    }
    if (dashboardCount > 0 || reportCount > 0) {
      final uses = <String>[];
      if (dashboardCount > 0) uses.add('$dashboardCount dashboards');
      if (reportCount > 0) uses.add('$reportCount relatórios');
      parts.add('Usada em ${uses.join(' e ')}.');
    } else {
      parts.add('Ainda não utilizada em dashboards ou relatórios.');
    }
    if (description == null || description.isEmpty) {
      parts.add('Sem descrição — recomendado documentar para reusabilidade.');
    }
    return parts.join(' ');
  }

  static String forDashboard({
    required String name,
    required String status,
    required int widgetCount,
    required int sectionCount,
    String? description,
    int reportCount = 0,
  }) {
    final parts = <String>[];
    parts.add('$name é um dashboard ${_statusLabel(status)}');
    parts.add('com $widgetCount widgets em $sectionCount seções.');
    if (reportCount > 0) {
      parts.add('Referenciado em $reportCount relatórios.');
    }
    if (description == null || description.isEmpty) {
      parts.add('Sem descrição documentada.');
    }
    return parts.join(' ');
  }

  static String forReport({
    required String name,
    required String status,
    required int blockCount,
    required int sectionCount,
    String? queryName,
    String? dashboardName,
    String? description,
  }) {
    final parts = <String>[];
    parts.add('$name é um relatório ${_statusLabel(status)}');
    parts.add('com $blockCount blocos em $sectionCount seções.');
    if (queryName != null) parts.add('Baseado na consulta $queryName.');
    if (dashboardName != null) {
      parts.add('Vinculado ao dashboard $dashboardName.');
    }
    if (description == null || description.isEmpty) {
      parts.add('Sem descrição documentada.');
    }
    return parts.join(' ');
  }

  static String _statusLabel(String status) => switch (status) {
        'active' => 'ativo',
        'draft' => 'em rascunho',
        'archived' => 'arquivado',
        'inactive' => 'inativo',
        'deprecated' => 'deprecado',
        _ => status,
      };

  // -------------------------------------------------------------------------
  // Build
  // -------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final dark = brightness == Brightness.dark;

    final bgColor = dark ? DelfosColors.infoSurfaceDark : DelfosColors.infoSurface;
    final fgColor = dark ? DelfosColors.infoDark : DelfosColors.info;

    return Container(
      padding: const EdgeInsets.all(DelfosSpacing.sm),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(DelfosRadius.md),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.auto_awesome,
            size: DelfosIconSizes.sm,
            color: fgColor,
          ),
          const SizedBox(width: DelfosSpacing.xs),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: fgColor,
                fontSize: compact ? 12 : 13,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
