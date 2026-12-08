import 'package:flutter/material.dart';

/// The round sign of the ecosystem: an icon in a disc. [filled] marks something
/// earned or done, the tonal default something merely shown.
class KoloMark extends StatelessWidget {
  const KoloMark(
    this.icon, {
    super.key,
    this.size = 88,
    this.filled = false,
    this.color,
    this.background,
  });

  final IconData icon;
  final double size;
  final bool filled;
  final Color? color;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: background ?? (filled ? cs.primary : cs.secondaryContainer),
      ),
      child: Icon(
        icon,
        size: size / 2,
        color: color ?? (filled ? cs.onPrimary : cs.onSecondaryContainer),
      ),
    );
  }
}
