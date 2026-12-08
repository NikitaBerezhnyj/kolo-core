import 'package:flutter/material.dart';

import '../tokens.dart';

/// Where a pager is: one dot a page, the current one stretched.
class KoloPageDots extends StatelessWidget {
  const KoloPageDots({super.key, required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 300);

    return Semantics(
      label: '${index + 1} / $count',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < count; i++)
            AnimatedContainer(
              duration: duration,
              margin: const EdgeInsets.symmetric(horizontal: KoloSpace.xs),
              width: i == index ? 24 : 8,
              height: 8,
              decoration: ShapeDecoration(
                color: i == index ? cs.primary : cs.outlineVariant,
                shape: const StadiumBorder(),
              ),
            ),
        ],
      ),
    );
  }
}
