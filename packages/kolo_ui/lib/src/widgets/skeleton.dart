import 'package:flutter/material.dart';

import '../tokens.dart';

/// A pulsing placeholder in the shape of content that is still loading.
class KoloSkeleton extends StatefulWidget {
  const KoloSkeleton({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = KoloRadius.mark,
  });

  final double width;
  final double height;
  final BorderRadius borderRadius;

  @override
  State<KoloSkeleton> createState() => _KoloSkeletonState();
}

class _KoloSkeletonState extends State<KoloSkeleton>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 0.5;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, _) => Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.05 + _controller.value * 0.06),
          borderRadius: widget.borderRadius,
        ),
      ),
    );
  }
}

/// The skeleton of a list of cards.
class KoloListSkeleton extends StatelessWidget {
  const KoloListSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final side = koloSidePadding(MediaQuery.sizeOf(context).width);
    // Fits a short box and, unlike a ListView, an unbounded one.
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: side, vertical: KoloSpace.md),
      child: Column(
        children: [
          for (var i = 0; i < 4; i++)
            const Padding(
              padding: EdgeInsets.only(bottom: KoloSpace.sm),
              child: KoloSkeleton(
                width: double.infinity,
                height: 72,
                borderRadius: KoloRadius.container,
              ),
            ),
        ],
      ),
    );
  }
}
