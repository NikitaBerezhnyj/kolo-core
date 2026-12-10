import 'package:flutter/material.dart';

import '../theme.dart';
import '../tokens.dart';

/// A titled card of rows, parted by hairlines.
class KoloSection extends StatelessWidget {
  const KoloSection({super.key, this.title, required this.children});

  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              KoloSpace.xs,
              KoloSpace.sm,
              KoloSpace.xs,
              KoloSpace.sm,
            ),
            child: Semantics(
              header: true,
              child: Text(
                title!,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: context.koloColors.accent,
                ),
              ),
            ),
          ),
        Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, child) in children.indexed) ...[
                if (i > 0)
                  const Divider(indent: KoloSpace.md, endIndent: KoloSpace.md),
                child,
              ],
            ],
          ),
        ),
      ],
    );
  }
}
