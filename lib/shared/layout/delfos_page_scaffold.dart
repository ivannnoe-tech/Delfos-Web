import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import 'delfos_page_header.dart';

class DelfosPageScaffold extends StatelessWidget {
  const DelfosPageScaffold({
    required this.title,
    required this.child,
    this.description,
    this.actions,
    super.key,
  });

  final String title;
  final String? description;
  final List<Widget>? actions;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: DelfosDurations.normal,
      curve: DelfosCurves.enterCurve,
      builder: (context, opacity, child) => Opacity(
        opacity: opacity,
        child: child,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(DelfosSpacing.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1280),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DelfosPageHeader(
                title: title,
                description: description,
                actions: actions,
              ),
              const SizedBox(height: DelfosSpacing.lg),
              child,
            ],
          ),
        ),
      ),
    );
  }
}
