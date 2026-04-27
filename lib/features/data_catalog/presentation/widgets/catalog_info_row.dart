import 'package:flutter/material.dart';

class CatalogInfoRow extends StatelessWidget {
  const CatalogInfoRow({
    required this.label,
    required this.value,
    super.key,
  });

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final displayValue = value == null || value!.trim().isEmpty ? '-' : value!;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 132,
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
          Expanded(
            child: SelectableText(displayValue),
          ),
        ],
      ),
    );
  }
}
