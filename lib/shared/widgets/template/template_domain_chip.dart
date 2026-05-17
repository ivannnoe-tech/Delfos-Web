import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';

/// Business domains a template can serve.
enum TemplateDomain {
  comercial,
  financeiro,
  operacional,
  fiscal,
  restaurante,
  delivery,
  estoque,
  clientes,
  vendas,
  suporte,
  executivo,
  custom,
  undefined,
}

class _DomainMapping {
  const _DomainMapping(this.label, this.icon, this.keywords);
  final String label;
  final IconData icon;
  final List<String> keywords;
}

const _domainMap = <TemplateDomain, _DomainMapping>{
  TemplateDomain.comercial: _DomainMapping(
    'Comercial',
    Icons.handshake_outlined,
    ['comercial', 'lead', 'pipeline'],
  ),
  TemplateDomain.financeiro: _DomainMapping(
    'Financeiro',
    Icons.account_balance_outlined,
    ['financ', 'receita', 'despesa', 'fluxo', 'caixa'],
  ),
  TemplateDomain.operacional: _DomainMapping(
    'Operacional',
    Icons.settings_suggest_outlined,
    ['operac', 'operation', 'sla', 'processo'],
  ),
  TemplateDomain.fiscal: _DomainMapping(
    'Fiscal',
    Icons.receipt_long_outlined,
    ['fiscal', 'imposto', 'nota', 'tribut'],
  ),
  TemplateDomain.restaurante: _DomainMapping(
    'Restaurante',
    Icons.restaurant_outlined,
    ['restaurante', 'mesa', 'cardapio', 'cardápio', 'cozinha'],
  ),
  TemplateDomain.delivery: _DomainMapping(
    'Delivery',
    Icons.delivery_dining_outlined,
    ['delivery', 'entrega', 'pedido online'],
  ),
  TemplateDomain.estoque: _DomainMapping(
    'Estoque',
    Icons.inventory_2_outlined,
    ['estoque', 'inventario', 'inventário', 'almoxarif'],
  ),
  TemplateDomain.clientes: _DomainMapping(
    'Clientes',
    Icons.groups_outlined,
    ['cliente', 'customer', 'crm', 'churn'],
  ),
  TemplateDomain.vendas: _DomainMapping(
    'Vendas',
    Icons.point_of_sale_outlined,
    ['venda', 'sales', 'faturamento', 'ticket'],
  ),
  TemplateDomain.suporte: _DomainMapping(
    'Suporte',
    Icons.support_agent_outlined,
    ['suporte', 'support', 'chamado', 'ticket de'],
  ),
  TemplateDomain.executivo: _DomainMapping(
    'Executivo',
    Icons.insights_outlined,
    ['executiv', 'overview', 'visao geral', 'visão geral', 'board'],
  ),
  TemplateDomain.custom: _DomainMapping(
    'Custom',
    Icons.tune_outlined,
    ['custom', 'personalizado'],
  ),
  TemplateDomain.undefined:
      _DomainMapping('Domínio não definido', Icons.help_outline, []),
};

/// Chip presenting the business domain a template addresses.
class TemplateDomainChip extends StatelessWidget {
  const TemplateDomainChip({
    required this.domain,
    this.suggested = false,
    this.compact = false,
    super.key,
  });

  final TemplateDomain domain;

  /// When true the chip indicates the domain was inferred from metadata.
  final bool suggested;

  final bool compact;

  static String labelFor(TemplateDomain domain) => _domainMap[domain]!.label;

  /// Deterministic heuristic: infers a domain from name/description/tags.
  ///
  /// Simple keyword matching — no AI, no model.
  static TemplateDomain suggestDomain({
    required String name,
    String? description,
    required List<String> tags,
  }) {
    final haystack = [
      name,
      description ?? '',
      ...tags,
    ].join(' ').toLowerCase();
    if (haystack.trim().isEmpty) return TemplateDomain.undefined;
    for (final entry in _domainMap.entries) {
      if (entry.key == TemplateDomain.undefined) continue;
      for (final keyword in entry.value.keywords) {
        if (haystack.contains(keyword)) return entry.key;
      }
    }
    return TemplateDomain.undefined;
  }

  @override
  Widget build(BuildContext context) {
    final mapping = _domainMap[domain]!;
    final brightness = Theme.of(context).brightness;
    final dark = brightness == Brightness.dark;
    final isUndefined = domain == TemplateDomain.undefined;
    final fg = isUndefined
        ? (dark ? DelfosColors.darkMutedText : DelfosColors.lightMutedText)
        : (dark ? DelfosColors.primaryDark : DelfosColors.primary);
    final bg = isUndefined
        ? (dark
            ? DelfosColors.darkSurfaceMuted
            : DelfosColors.lightSurfaceMuted)
        : (dark ? DelfosColors.primary50Dark : DelfosColors.primary50);

    final chip = Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? DelfosSpacing.xs : DelfosSpacing.sm,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(mapping.icon, size: DelfosIconSizes.xs, color: fg),
          const SizedBox(width: 4),
          Text(
            mapping.label,
            style: TextStyle(
              color: fg,
              fontSize: compact ? 11 : 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (suggested && !isUndefined) ...[
            const SizedBox(width: 4),
            Icon(
              Icons.auto_awesome_outlined,
              size: DelfosIconSizes.xs - 2,
              color: fg,
            ),
          ],
        ],
      ),
    );

    if (!suggested) return chip;
    return Tooltip(
      message: isUndefined
          ? 'Defina nome, descrição ou tags para sugerir um domínio.'
          : 'Domínio sugerido a partir dos metadados declarados.',
      child: chip,
    );
  }
}
