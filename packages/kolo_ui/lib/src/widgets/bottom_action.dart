import 'package:flutter/material.dart';

import '../tokens.dart';

/// The screen's main action, pinned at the bottom: pass it to
/// `Scaffold.bottomNavigationBar`. [secondary] is the quiet alternative.
class KoloBottomAction extends StatelessWidget {
  const KoloBottomAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.secondary,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Widget? secondary;

  @override
  Widget build(BuildContext context) {
    final side = KoloSpace.md + koloGutter(MediaQuery.sizeOf(context).width);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(side, KoloSpace.sm, side, KoloSpace.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
                textStyle: Theme.of(context).textTheme.titleMedium,
              ),
              onPressed: onPressed,
              icon: icon == null ? null : Icon(icon),
              label: Text(label, textAlign: TextAlign.center),
            ),
            if (secondary != null) ...[
              const SizedBox(height: KoloSpace.xs),
              secondary!,
            ],
          ],
        ),
      ),
    );
  }
}
