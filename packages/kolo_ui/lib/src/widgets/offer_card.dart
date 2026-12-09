import 'package:flutter/material.dart';

import '../tokens.dart';

/// An optional suggestion on home: what it is for, one action to take it,
/// and one to put it aside. Show one at a time; the app decides when and
/// remembers the answer. [extra] sits between the text and the buttons.
class KoloOfferCard extends StatelessWidget {
  const KoloOfferCard({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    required this.acceptLabel,
    required this.onAccept,
    required this.declineLabel,
    required this.onDecline,
    this.extra,
  });

  final IconData icon;
  final String title;
  final String body;
  final String acceptLabel;
  final VoidCallback onAccept;
  final String declineLabel;
  final VoidCallback onDecline;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(KoloSpace.md),
        child: AnimatedSize(
          duration: koloDuration(context, const Duration(milliseconds: 220)),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 22, color: cs.primary),
                  const SizedBox(width: KoloSpace.sm),
                  Expanded(
                    child: Text(title, style: theme.textTheme.titleMedium),
                  ),
                ],
              ),
              const SizedBox(height: KoloSpace.sm),
              Text(
                body,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
              ),
              if (extra != null) ...[
                const SizedBox(height: KoloSpace.md),
                extra!,
              ],
              const SizedBox(height: KoloSpace.md),
              OverflowBar(
                alignment: MainAxisAlignment.end,
                overflowAlignment: OverflowBarAlignment.end,
                overflowDirection: VerticalDirection.up,
                spacing: KoloSpace.sm,
                children: [
                  TextButton(onPressed: onDecline, child: Text(declineLabel)),
                  FilledButton.tonal(
                    onPressed: onAccept,
                    child: Text(acceptLabel),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
