import 'package:flutter/material.dart';

import 'package:delfos_web/core/theme/tokens.dart';

/// Badge compacto e tonal que exibe o tipo semantico de um campo de dados.
///
/// Mapeia um [semanticType] (string) para icone, rotulo PT-BR e tom de cor,
/// respeitando light/dark theme.
class SemanticTypeBadge extends StatelessWidget {
  const SemanticTypeBadge({
    required this.semanticType,
    this.compact = false,
    this.showTooltip = true,
    super.key,
  });

  /// Tipo semantico do campo (ex.: `'currency'`, `'date'`, `'customer'`).
  final String semanticType;

  /// Quando `true`, usa padding e fonte menores.
  final bool compact;

  /// Quando `true`, envolve o badge em um [Tooltip].
  final bool showTooltip;

  // ---------------------------------------------------------------------------
  // Type mapping
  // ---------------------------------------------------------------------------

  static const _typeMap = <String, _SemanticEntry>{
    'currency': _SemanticEntry(Icons.attach_money, 'Moeda', _Tone.success),
    'percentage': _SemanticEntry(Icons.percent, 'Percentual', _Tone.info),
    'date': _SemanticEntry(Icons.calendar_today, 'Data', _Tone.primary),
    'datetime': _SemanticEntry(Icons.schedule, 'Data/Hora', _Tone.primary),
    'customer': _SemanticEntry(Icons.person, 'Cliente', _Tone.purple),
    'product': _SemanticEntry(Icons.inventory_2, 'Produto', _Tone.info),
    'category': _SemanticEntry(Icons.category, 'Categoria', _Tone.neutral),
    'city': _SemanticEntry(Icons.location_city, 'Cidade', _Tone.info),
    'region': _SemanticEntry(Icons.map, 'Regiao', _Tone.info),
    'status': _SemanticEntry(Icons.toggle_on, 'Status', _Tone.warning),
    'identifier':
        _SemanticEntry(Icons.fingerprint, 'Identificador', _Tone.neutral),
    'email': _SemanticEntry(Icons.email, 'E-mail', _Tone.info),
    'phone': _SemanticEntry(Icons.phone, 'Telefone', _Tone.info),
    'quantity': _SemanticEntry(Icons.numbers, 'Quantidade', _Tone.success),
    'score': _SemanticEntry(Icons.star, 'Score', _Tone.warning),
    'boolean': _SemanticEntry(Icons.check_circle, 'Booleano', _Tone.neutral),
    'url': _SemanticEntry(Icons.link, 'URL', _Tone.info),
    'document': _SemanticEntry(Icons.description, 'Documento', _Tone.neutral),
    'string': _SemanticEntry(Icons.text_fields, 'Texto', _Tone.neutral),
    'number': _SemanticEntry(Icons.tag, 'Numero', _Tone.success),
    'integer': _SemanticEntry(Icons.tag, 'Inteiro', _Tone.success),
    'money': _SemanticEntry(Icons.attach_money, 'Moeda', _Tone.success),
    'object': _SemanticEntry(Icons.data_object, 'Objeto', _Tone.warning),
    'array': _SemanticEntry(Icons.data_array, 'Lista', _Tone.warning),
    'enum': _SemanticEntry(Icons.list, 'Enumeracao', _Tone.info),
    'unknown':
        _SemanticEntry(Icons.help_outline, 'Desconhecido', _Tone.danger),
  };

  static const _fallback =
      _SemanticEntry(Icons.help_outline, 'Desconhecido', _Tone.danger);

  // ---------------------------------------------------------------------------
  // Static helpers
  // ---------------------------------------------------------------------------

  /// Retorna o rotulo PT-BR para o [type] informado.
  static String labelFor(String type) =>
      (_typeMap[type.toLowerCase()] ?? _fallback).label;

  /// Retorna o [IconData] associado ao [type] informado.
  static IconData iconFor(String type) =>
      (_typeMap[type.toLowerCase()] ?? _fallback).icon;

  // ---------------------------------------------------------------------------
  // Color resolution
  // ---------------------------------------------------------------------------

  static ({Color fg, Color bg}) _resolveColors(
    _Tone tone,
    BuildContext context,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final theme = Theme.of(context);

    switch (tone) {
      case _Tone.success:
        return (
          fg: isDark ? DelfosColors.successDark : DelfosColors.success,
          bg: isDark
              ? DelfosColors.successSurfaceDark
              : DelfosColors.successSurface,
        );
      case _Tone.info:
        return (
          fg: isDark ? DelfosColors.infoDark : DelfosColors.info,
          bg: isDark ? DelfosColors.infoSurfaceDark : DelfosColors.infoSurface,
        );
      case _Tone.warning:
        return (
          fg: isDark ? DelfosColors.warningDark : DelfosColors.warning,
          bg: isDark
              ? DelfosColors.warningSurfaceDark
              : DelfosColors.warningSurface,
        );
      case _Tone.danger:
        return (
          fg: isDark ? DelfosColors.dangerDark : DelfosColors.danger,
          bg: isDark
              ? DelfosColors.dangerSurfaceDark
              : DelfosColors.dangerSurface,
        );
      case _Tone.purple:
        return (
          fg: isDark ? DelfosColors.purpleDark : DelfosColors.purple,
          bg: isDark
              ? DelfosColors.purpleSurfaceDark
              : DelfosColors.purpleSurface,
        );
      case _Tone.primary:
        final fg = isDark ? DelfosColors.primaryDark : DelfosColors.primary;
        return (fg: fg, bg: fg.withValues(alpha: 0.12));
      case _Tone.neutral:
        return (
          fg: theme.colorScheme.onSurface,
          bg: theme.colorScheme.surfaceContainerHighest,
        );
    }
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final entry = _typeMap[semanticType.toLowerCase()] ?? _fallback;
    final colors = _resolveColors(entry.tone, context);

    final badge = Container(
      constraints: const BoxConstraints(maxWidth: 160),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? DelfosSpacing.xs : DelfosSpacing.sm,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: colors.bg,
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            entry.icon,
            size: DelfosIconSizes.xs,
            color: colors.fg,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              entry.label,
              style: TextStyle(
                fontSize: compact ? 11 : 12,
                fontWeight: FontWeight.w600,
                color: colors.fg,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ],
      ),
    );

    if (!showTooltip) return badge;

    return Tooltip(
      message: 'Tipo semantico: ${entry.label}',
      child: badge,
    );
  }
}

// -----------------------------------------------------------------------------
// Private helpers
// -----------------------------------------------------------------------------

enum _Tone { success, info, warning, danger, purple, primary, neutral }

class _SemanticEntry {
  const _SemanticEntry(this.icon, this.label, this.tone);

  final IconData icon;
  final String label;
  final _Tone tone;
}
