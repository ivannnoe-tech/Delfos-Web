import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';

/// Local search field of the catalog screens.
///
/// Identity follows the canonical visual reference
/// (`docs/visual-reference/delfos-app.html`: `.search`): a 36px-tall pill on a
/// muted surface, a transparent border that turns primary on focus (and the
/// surface lightens to white), a leading search glyph and a clear action when
/// there is text. Light and dark resolve via [Brightness].
class CatalogSearchField extends StatefulWidget {
  const CatalogSearchField({
    required this.controller,
    required this.onChanged,
    required this.hintText,
    super.key,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String hintText;

  @override
  State<CatalogSearchField> createState() => _CatalogSearchFieldState();
}

class _CatalogSearchFieldState extends State<CatalogSearchField> {
  final FocusNode _focusNode = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
  }

  void _onFocusChanged() {
    if (_focused != _focusNode.hasFocus) {
      setState(() => _focused = _focusNode.hasFocus);
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    // `.search`: muted surface at rest; on focus the surface lightens to the
    // base surface and the border turns primary.
    final background = _focused
        ? colors.surface
        : DelfosShellColors.mutedSurface(theme.brightness);
    final border = _focused ? colors.primary : Colors.transparent;
    final hasText = widget.controller.text.isNotEmpty;

    return AnimatedContainer(
      duration: DelfosDurations.fast,
      curve: DelfosCurves.defaultCurve,
      height: 36,
      decoration: BoxDecoration(
        color: background,
        border: Border.all(color: border),
        borderRadius: BorderRadius.circular(DelfosRadius.sm),
      ),
      padding: const EdgeInsets.symmetric(horizontal: DelfosSpacing.sm),
      child: Row(
        children: [
          Icon(Icons.search, size: 18, color: colors.onSurfaceVariant),
          const SizedBox(width: DelfosSpacing.xs),
          Expanded(
            child: TextField(
              controller: widget.controller,
              focusNode: _focusNode,
              onChanged: (value) {
                widget.onChanged(value);
                // Rebuild so the clear action follows the text content.
                setState(() {});
              },
              textInputAction: TextInputAction.search,
              style: theme.textTheme.bodyMedium,
              decoration: InputDecoration(
                hintText: widget.hintText,
                hintStyle: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.outline,
                ),
                // Strip the Material box so only the `.search` pill shows.
                isDense: true,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          if (hasText)
            Semantics(
              // The clear glyph is a real action: expose it as a focusable,
              // labelled button so it is reachable by keyboard and screen
              // readers, not just by pointer.
              button: true,
              label: 'Limpar busca',
              child: Tooltip(
                message: 'Limpar busca',
                child: InkResponse(
                  radius: 16,
                  onTap: () {
                    widget.controller.clear();
                    widget.onChanged('');
                    setState(() {});
                  },
                  child: Icon(
                    Icons.close,
                    size: 16,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
