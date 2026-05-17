import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';

/// Discrete, premium onboarding hint.
///
/// A slim horizontal card that guides the user toward the next declarative
/// step without feeling like a heavy tutorial. Safe to place inside empty
/// states or side panels.
class OnboardingHintCard extends StatelessWidget {
  const OnboardingHintCard({
    required this.message,
    this.title,
    this.icon = Icons.tips_and_updates_outlined,
    this.onDismiss,
    super.key,
  });

  final String message;
  final String? title;
  final IconData icon;

  /// Optional dismiss handler — when set, a discreet close button appears.
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final accent = dark ? DelfosColors.primaryDark : DelfosColors.primary;
    final bg = dark ? DelfosColors.primary50Dark : DelfosColors.primary50;
    final textColor = dark ? DelfosColors.darkText : DelfosColors.lightText;
    final mutedColor =
        dark ? DelfosColors.darkMutedText : DelfosColors.lightMutedText;

    return Container(
      padding: const EdgeInsets.all(DelfosSpacing.sm),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(DelfosRadius.md),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: DelfosIconSizes.md, color: accent),
          const SizedBox(width: DelfosSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (title != null && title!.isNotEmpty) ...[
                  Text(
                    title!,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                ],
                Text(
                  message,
                  style: TextStyle(
                    color: mutedColor,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          if (onDismiss != null)
            InkWell(
              onTap: onDismiss,
              borderRadius: BorderRadius.circular(DelfosRadius.sm),
              child: Padding(
                padding: const EdgeInsets.all(2),
                child: Icon(
                  Icons.close,
                  size: DelfosIconSizes.sm,
                  color: mutedColor,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
