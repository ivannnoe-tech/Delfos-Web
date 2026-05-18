import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';

/// Small declarative multi-value input: type a value, press enter, it becomes
/// a removable chip. Used for tags, aliases and related-key lists. Purely a
/// metadata editor — no lookup, no validation beyond trimming/dedup.
class SemanticTagInput extends StatefulWidget {
  const SemanticTagInput({
    required this.label,
    required this.values,
    required this.onChanged,
    this.helperText,
    super.key,
  });

  final String label;
  final List<String> values;
  final ValueChanged<List<String>> onChanged;
  final String? helperText;

  @override
  State<SemanticTagInput> createState() => _SemanticTagInputState();
}

class _SemanticTagInputState extends State<SemanticTagInput> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _add() {
    final value = _controller.text.trim();
    if (value.isEmpty || widget.values.contains(value)) {
      _controller.clear();
      return;
    }
    widget.onChanged([...widget.values, value]);
    _controller.clear();
  }

  void _remove(String value) {
    widget.onChanged(widget.values.where((v) => v != value).toList());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: theme.textTheme.labelLarge),
        const SizedBox(height: DelfosSpacing.xxs),
        if (widget.values.isNotEmpty)
          Wrap(
            spacing: DelfosSpacing.xs,
            runSpacing: DelfosSpacing.xs,
            children: [
              for (final value in widget.values)
                InputChip(
                  label: Text(value),
                  onDeleted: () => _remove(value),
                  deleteIcon: const Icon(Icons.close, size: 16),
                ),
            ],
          ),
        const SizedBox(height: DelfosSpacing.xxs),
        TextField(
          controller: _controller,
          decoration: InputDecoration(
            hintText: 'Adicionar e pressionar Enter',
            helperText: widget.helperText,
            suffixIcon: IconButton(
              icon: const Icon(Icons.add, size: 18),
              tooltip: 'Adicionar',
              onPressed: _add,
            ),
          ),
          onSubmitted: (_) => _add(),
        ),
      ],
    );
  }
}
