// Size note: this widget file is above the 500-line guideline (see
// CLAUDE.md / AGENTS.md). Breaking it into smaller widgets is deferred to a
// dedicated, test-driven refactor that keeps the demo/foundation behavior
// unchanged.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/error/app_error.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/security/sensitive_values.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../application/data_catalog_providers.dart';
import '../../domain/dashboard_definition.dart';
import '../../domain/dashboard_preview_result.dart';
import 'dashboard_preview_widget_card.dart';

class DashboardPreviewDemoPanel extends StatelessWidget {
  const DashboardPreviewDemoPanel({
    required this.definition,
    super.key,
  });

  final DashboardDefinition definition;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: DelfosSpacing.xs),
      child: DelfosButton(
        label: 'Abrir preview em tela cheia',
        icon: Icons.open_in_full,
        onPressed: () {
          context.go(AppRoutes.dashboardDefinitionPreviewPath(definition.id));
        },
        variant: DelfosButtonVariant.secondary,
      ),
    );
  }
}

class DashboardPreviewContent extends ConsumerWidget {
  const DashboardPreviewContent({
    required this.dashboardDefinitionId,
    super.key,
  });

  final String dashboardDefinitionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final definitions = ref.watch(dashboardDefinitionsProvider);
    final preview = ref.watch(
      dashboardPreviewFamilyProvider(dashboardDefinitionId),
    );
    final definition = _findDefinition(
      definitions.valueOrNull,
      dashboardDefinitionId,
    );

    return preview.when(
      loading: () => const DelfosLoadingState(
        message: 'Carregando preview demo do dashboard',
      ),
      error: (error, _) => _PreviewErrorState(error: error),
      data: (result) => _DashboardPreviewResult(
        result: result,
        definition: definition,
      ),
    );
  }
}

class _PreviewErrorState extends StatelessWidget {
  const _PreviewErrorState({required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) {
    if (error is AppError) {
      final appError = error as AppError;
      if (appError.type == AppErrorType.configurationIncomplete) {
        return DelfosConfigurationState(description: appError.message);
      }

      return DelfosErrorState(
        title: 'Não foi possível gerar o preview demo.',
        description: appError.message,
        requestId: appError.requestId,
        correlationId: appError.correlationId,
      );
    }

    return const DelfosErrorState(
      title: 'Não foi possível gerar o preview demo.',
      description: 'Tente novamente em instantes.',
    );
  }
}

class _DashboardPreviewResult extends StatelessWidget {
  const _DashboardPreviewResult({
    required this.result,
    required this.definition,
  });

  final DashboardPreviewResult result;
  final DashboardDefinition? definition;

  @override
  Widget build(BuildContext context) {
    final sections = _buildSectionGroups(
      definition: definition,
      widgets: result.widgets,
    );
    final widgetsCount = _readMetaInt(result.meta, 'widgetsCount') ??
        _readMetaInt(result.meta, 'widgetCount') ??
        result.widgets.length;
    final readyWidgetsCount = _readMetaInt(result.meta, 'readyWidgetsCount') ??
        result.widgets.where((widget) => widget.status == 'ready').length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _PreviewHeader(
          mode: result.mode,
          dashboardKey: result.dashboardKey,
          dashboardTitle: _dashboardTitle(result, definition),
          generatedAt: result.generatedAt,
          sectionsCount: sections.length,
          widgetsCount: widgetsCount,
          readyWidgetsCount: readyWidgetsCount,
        ),
        const SizedBox(height: DelfosSpacing.md),
        if (result.widgets.isEmpty)
          const DelfosEmptyState(
            title: 'Nenhum widget gerado no preview demo.',
            description:
                'A API retornou o dashboard demo sem widgets renderizáveis.',
          )
        else
          _SectionList(sections: sections),
      ],
    );
  }
}

class _PreviewHeader extends StatelessWidget {
  const _PreviewHeader({
    required this.mode,
    required this.dashboardKey,
    required this.dashboardTitle,
    required this.generatedAt,
    required this.sectionsCount,
    required this.widgetsCount,
    required this.readyWidgetsCount,
  });

  final String mode;
  final String dashboardKey;
  final String dashboardTitle;
  final String generatedAt;
  final int sectionsCount;
  final int widgetsCount;
  final int readyWidgetsCount;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return DelfosCard(
      title: dashboardTitle,
      trailing: CatalogBadge(
        label: 'mode=$mode',
        tone: CatalogBadgeTone.info,
        compact: true,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Preview Demo',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: DelfosSpacing.sm),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(DelfosSpacing.sm),
            decoration: BoxDecoration(
              color: colors.tertiaryContainer.withValues(alpha: 0.42),
              borderRadius: BorderRadius.circular(DelfosRadius.sm),
              border: Border.all(color: colors.outlineVariant),
            ),
            child: Text(
              'Dados demonstrativos gerados pela API para preview. '
              'Não representam dados operacionais reais.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
            ),
          ),
          const SizedBox(height: DelfosSpacing.sm),
          Wrap(
            spacing: DelfosSpacing.sm,
            runSpacing: DelfosSpacing.sm,
            children: [
              _PreviewStat(label: 'Seções', value: '$sectionsCount'),
              _PreviewStat(label: 'Gerado em', value: generatedAt),
              _PreviewStat(
                label: 'Widgets ready',
                value: '$readyWidgetsCount / $widgetsCount',
              ),
              _PreviewStat(label: 'Dashboard key', value: dashboardKey),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionList extends StatelessWidget {
  const _SectionList({required this.sections});

  final List<_PreviewSectionGroup> sections;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var index = 0; index < sections.length; index += 1) ...[
          _PreviewSection(group: sections[index]),
          if (index < sections.length - 1)
            const SizedBox(height: DelfosSpacing.xl),
        ],
      ],
    );
  }
}

class _PreviewSection extends StatelessWidget {
  const _PreviewSection({required this.group});

  final _PreviewSectionGroup group;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return KeyedSubtree(
      key: ValueKey('dashboard-preview-section-${group.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            group.title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          if (group.description != null) ...[
            const SizedBox(height: DelfosSpacing.xs),
            Text(
              group.description!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
            ),
          ],
          if (group.metadata.isNotEmpty) ...[
            const SizedBox(height: DelfosSpacing.xs),
            Theme(
              data: Theme.of(context).copyWith(
                dividerColor:
                    Theme.of(context).dividerColor.withValues(alpha: 0),
              ),
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                childrenPadding: EdgeInsets.zero,
                title: const Text('Detalhes da seção'),
                children: [
                  CatalogMetadataBlock(
                    values: sanitizeDeclarativeMetadata(group.metadata),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: DelfosSpacing.md),
          if (group.widgets.isEmpty)
            const DelfosEmptyState(
              title: 'Nenhum widget nesta seção.',
              description:
                  'A estrutura declarativa desta seção não possui widgets no preview demo.',
            )
          else
            _WidgetGrid(widgets: group.widgets),
        ],
      ),
    );
  }
}

class _PreviewStat extends StatelessWidget {
  const _PreviewStat({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      constraints: const BoxConstraints(minWidth: 180),
      padding: const EdgeInsets.symmetric(
        horizontal: DelfosSpacing.sm,
        vertical: DelfosSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: DelfosSpacing.xxs),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],
      ),
    );
  }
}

class _WidgetGrid extends StatelessWidget {
  const _WidgetGrid({required this.widgets});

  final List<DashboardPreviewWidget> widgets;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = _columnCount(constraints.maxWidth);
        final width =
            (constraints.maxWidth - (DelfosSpacing.md * (columns - 1))) /
                columns;

        return Wrap(
          spacing: DelfosSpacing.md,
          runSpacing: DelfosSpacing.md,
          children: [
            for (final widget in widgets)
              SizedBox(
                width: width,
                child: DashboardPreviewWidgetCard(widget: widget),
              ),
          ],
        );
      },
    );
  }
}

class _PreviewSectionGroup {
  const _PreviewSectionGroup({
    required this.id,
    required this.title,
    required this.widgets,
    this.description,
    this.metadata = const {},
  });

  final String id;
  final String title;
  final String? description;
  final Map<String, Object?> metadata;
  final List<DashboardPreviewWidget> widgets;
}

class _SectionSpec {
  const _SectionSpec({
    required this.id,
    required this.title,
    required this.widgetKeys,
    this.description,
    this.metadata = const {},
  });

  final String id;
  final String title;
  final String? description;
  final Map<String, Object?> metadata;
  final Set<String> widgetKeys;
}

int _columnCount(double width) {
  if (width >= 1120) {
    return 3;
  }
  if (width >= 720) {
    return 2;
  }
  return 1;
}

List<_PreviewSectionGroup> _buildSectionGroups({
  required DashboardDefinition? definition,
  required List<DashboardPreviewWidget> widgets,
}) {
  final specs = _sectionSpecs(definition);
  if (specs.isEmpty) {
    return [
      _PreviewSectionGroup(
        id: 'overview',
        title: 'Visão geral',
        widgets: widgets,
      ),
    ];
  }

  final buckets = <String, List<DashboardPreviewWidget>>{
    for (final spec in specs) spec.id: <DashboardPreviewWidget>[],
  };
  final fallbackWidgets = <DashboardPreviewWidget>[];
  final declarations = _widgetDeclarations(definition);

  for (final widget in widgets) {
    final sectionId = _sectionIdForWidget(
      widget: widget,
      specs: specs,
      declaration: declarations[widget.widgetKey],
    );

    if (sectionId == null) {
      fallbackWidgets.add(widget);
    } else {
      buckets[sectionId]!.add(widget);
    }
  }

  return [
    for (final spec in specs)
      _PreviewSectionGroup(
        id: spec.id,
        title: spec.title,
        description: spec.description,
        metadata: spec.metadata,
        widgets: buckets[spec.id] ?? const [],
      ),
    if (fallbackWidgets.isNotEmpty)
      _PreviewSectionGroup(
        id: 'fallback',
        title: 'Widgets sem seção',
        widgets: fallbackWidgets,
      ),
  ];
}

List<_SectionSpec> _sectionSpecs(DashboardDefinition? definition) {
  if (definition == null || definition.sections.isEmpty) {
    return const [];
  }

  return [
    for (var index = 0; index < definition.sections.length; index += 1)
      _sectionSpec(definition.sections[index], index),
  ];
}

_SectionSpec _sectionSpec(Map<String, Object?> section, int index) {
  final rawId = _readFirstString(section, const [
    'id',
    'sectionId',
    'key',
    'sectionKey',
  ]);
  final id = rawId ?? 'section-${index + 1}';
  final title = _readFirstString(section, const [
        'title',
        'name',
        'label',
      ]) ??
      _humanize(id);

  return _SectionSpec(
    id: id,
    title: title,
    description: _readFirstString(section, const ['description', 'summary']),
    metadata: _safeMap(section['metadata']),
    widgetKeys: _sectionWidgetKeys(section),
  );
}

Map<String, Map<String, Object?>> _widgetDeclarations(
  DashboardDefinition? definition,
) {
  if (definition == null || definition.widgets.isEmpty) {
    return const {};
  }

  return {
    for (final widget in definition.widgets)
      if (_declarationWidgetKey(widget) case final key?) key: widget,
  };
}

String? _sectionIdForWidget({
  required DashboardPreviewWidget widget,
  required List<_SectionSpec> specs,
  required Map<String, Object?>? declaration,
}) {
  for (final spec in specs) {
    if (spec.widgetKeys.contains(widget.widgetKey)) {
      return spec.id;
    }
  }

  final sectionRef =
      declaration == null ? null : _declarationSectionRef(declaration);
  if (sectionRef == null) {
    return null;
  }

  for (final spec in specs) {
    if (_matchesSection(spec, sectionRef)) {
      return spec.id;
    }
  }

  return null;
}

bool _matchesSection(_SectionSpec spec, String ref) {
  final normalizedRef = ref.toLowerCase().trim();
  return normalizedRef == spec.id.toLowerCase().trim() ||
      normalizedRef == spec.title.toLowerCase().trim();
}

Set<String> _sectionWidgetKeys(Map<String, Object?> section) {
  final values = <String>{};
  for (final field in const ['widgets', 'widgetKeys', 'widgetIds']) {
    final raw = section[field];
    if (raw is List) {
      for (final item in raw) {
        if (item is String && item.trim().isNotEmpty) {
          values.add(item.trim());
        }
        if (item is Map) {
          final normalized = _safeMap(item);
          final key = _declarationWidgetKey(normalized);
          if (key != null) {
            values.add(key);
          }
        }
      }
    }
  }
  return values;
}

String? _declarationWidgetKey(Map<String, Object?> widget) {
  return _readFirstString(widget, const ['widgetKey', 'key', 'id']);
}

String? _declarationSectionRef(Map<String, Object?> widget) {
  return _readFirstString(widget, const [
        'sectionId',
        'sectionKey',
        'sectionRef',
        'section',
        'sectionName',
      ]) ??
      _readFirstString(_safeMap(widget['layout']), const [
        'sectionId',
        'sectionKey',
        'section',
      ]);
}

String? _readFirstString(Map<String, Object?> values, List<String> keys) {
  for (final key in keys) {
    final value = values[key];
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
    if (value is Map) {
      final nested = _readFirstString(_safeMap(value), const [
        'id',
        'key',
        'sectionId',
        'sectionKey',
        'title',
        'name',
      ]);
      if (nested != null) {
        return nested;
      }
    }
  }
  return null;
}

Map<String, Object?> _safeMap(Object? value) {
  if (value is! Map) {
    return const {};
  }

  return {
    for (final entry in value.entries)
      if (entry.key != null) entry.key.toString(): entry.value,
  };
}

String _dashboardTitle(
  DashboardPreviewResult result,
  DashboardDefinition? definition,
) {
  if (definition != null && definition.name.trim().isNotEmpty) {
    return definition.name.trim();
  }

  final metaTitle = result.meta['dashboardTitle'] ?? result.meta['title'];
  if (metaTitle is String && metaTitle.trim().isNotEmpty) {
    return metaTitle.trim();
  }

  return result.dashboardKey
      .split(RegExp('[_-]+'))
      .where((part) => part.trim().isNotEmpty)
      .map((part) => part[0].toUpperCase() + part.substring(1))
      .join(' ');
}

String _humanize(String value) {
  final parts = value
      .split(RegExp('[_-]+'))
      .where((part) => part.trim().isNotEmpty)
      .toList(growable: false);
  if (parts.isEmpty) {
    return value;
  }

  return parts
      .map((part) => part[0].toUpperCase() + part.substring(1))
      .join(' ');
}

DashboardDefinition? _findDefinition(
  List<DashboardDefinition>? definitions,
  String id,
) {
  if (definitions == null) {
    return null;
  }

  for (final definition in definitions) {
    if (definition.id == id) {
      return definition;
    }
  }
  return null;
}

int? _readMetaInt(Map<String, Object?> meta, String key) {
  final value = meta[key];
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  return null;
}
