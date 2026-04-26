enum DelfosWidgetCategory {
  layout,
  action,
  form,
  data,
  feedback,
  overlay,
  chart,
}

class DelfosWidgetCatalogEntry {
  const DelfosWidgetCatalogEntry({
    required this.name,
    required this.category,
    required this.description,
  });

  final String name;
  final DelfosWidgetCategory category;
  final String description;
}

const delfosWidgetCatalog = [
  DelfosWidgetCatalogEntry(
    name: 'DelfosAppShell',
    category: DelfosWidgetCategory.layout,
    description: 'Estrutura geral com sidebar, topbar e área de conteúdo.',
  ),
  DelfosWidgetCatalogEntry(
    name: 'DelfosPageScaffold',
    category: DelfosWidgetCategory.layout,
    description: 'Base de página com header e espaçamento padronizados.',
  ),
  DelfosWidgetCatalogEntry(
    name: 'DelfosButton',
    category: DelfosWidgetCategory.action,
    description: 'Botão com variantes semânticas do design system.',
  ),
  DelfosWidgetCatalogEntry(
    name: 'DelfosCard',
    category: DelfosWidgetCategory.data,
    description: 'Card base para agrupamento de conteúdo.',
  ),
  DelfosWidgetCatalogEntry(
    name: 'DelfosLoadingState',
    category: DelfosWidgetCategory.feedback,
    description: 'Estado visual de carregamento.',
  ),
  DelfosWidgetCatalogEntry(
    name: 'DelfosEmptyState',
    category: DelfosWidgetCategory.feedback,
    description: 'Estado visual para ausência de dados.',
  ),
  DelfosWidgetCatalogEntry(
    name: 'DelfosErrorState',
    category: DelfosWidgetCategory.feedback,
    description: 'Estado visual de erro seguro com retry opcional.',
  ),
  DelfosWidgetCatalogEntry(
    name: 'ChartRenderer',
    category: DelfosWidgetCategory.chart,
    description: 'Contrato abstrato para visualizações analíticas.',
  ),
];
