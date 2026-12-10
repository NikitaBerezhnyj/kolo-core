import 'package:flutter/material.dart';

import '../l10n/kolo_localizations.dart';
import '../theme.dart';
import '../tokens.dart';
import 'bottom_action.dart';
import 'mark.dart';
import 'page_dots.dart';
import 'section.dart';

/// What an achievement shows; the app decides what earns it.
class KoloAchievement {
  const KoloAchievement({
    required this.icon,
    required this.title,
    required this.description,
    required this.achieved,
    this.badge,
    this.progress,
    this.progressText,
  });

  final IconData icon;
  final String title;
  final String description;
  final bool achieved;

  /// A very short mark on the circle, like a level number, that tells apart
  /// achievements sharing an icon.
  final String? badge;

  /// From 0 to 1, shown with [progressText] until it is achieved.
  final double? progress;
  final String? progressText;
}

/// A titled card of round achievements, three in a row. A tap opens the
/// details; an earned one can be shared from there.
class KoloAchievementSection extends StatelessWidget {
  const KoloAchievementSection({
    super.key,
    required this.title,
    required this.achievements,
    required this.onShare,
  });

  final String title;
  final List<KoloAchievement> achievements;
  final ValueChanged<KoloAchievement> onShare;

  @override
  Widget build(BuildContext context) => KoloSection(
    title: title,
    children: [
      Padding(
        padding: const EdgeInsets.all(KoloSpace.sm),
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Large text needs the width of two columns for its words.
            final columns = MediaQuery.textScalerOf(context).scale(10) > 13
                ? 2
                : 3;
            return Wrap(
              children: [
                for (final achievement in achievements)
                  SizedBox(
                    width: constraints.maxWidth / columns,
                    child: _Tile(
                      achievement,
                      onTap: () => showDialog<void>(
                        context: context,
                        builder: (_) => _Details(achievement, onShare),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    ],
  );
}

class _Medal extends StatelessWidget {
  const _Medal(this.achievement, {this.size = 80});

  final KoloAchievement achievement;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final achieved = achievement.achieved;
    final badge = achievement.badge;
    final mark = ExcludeSemantics(
      child: KoloMark(
        achievement.icon,
        size: size,
        filled: achieved,
        background: achieved ? null : cs.surfaceContainerHighest,
        color: achieved ? null : cs.onSurfaceVariant,
      ),
    );
    if (badge == null) return mark;

    // Grows with the text setting only as far as the icon stays visible.
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.5);
    final height = scaler.scale(size * 0.35);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        mark,
        PositionedDirectional(
          end: -KoloSpace.xs,
          bottom: -KoloSpace.xs,
          child: Container(
            height: height,
            constraints: BoxConstraints(minWidth: height),
            padding: const EdgeInsets.symmetric(horizontal: KoloSpace.xs),
            decoration: ShapeDecoration(
              color: achieved ? cs.primaryContainer : cs.onSurfaceVariant,
              shape: StadiumBorder(
                side: BorderSide(
                  color: theme.cardTheme.color ?? cs.surface,
                  width: 2,
                ),
              ),
            ),
            child: Center(
              widthFactor: 1,
              child: Text(
                badge,
                textScaler: scaler,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontSize: size * 0.175,
                  height: 1,
                  color: achieved ? cs.onPrimaryContainer : cs.surface,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile(this.achievement, {required this.onTap});

  final KoloAchievement achievement;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Semantics(
      button: true,
      value: achievement.achieved
          ? KoloLocalizations.of(context).achievementCompleted
          : null,
      child: InkWell(
        onTap: onTap,
        borderRadius: KoloRadius.inner,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: KoloSpace.xs,
            vertical: KoloSpace.sm,
          ),
          child: Column(
            children: [
              _Medal(achievement),
              const SizedBox(height: KoloSpace.sm),
              Text(
                achievement.title,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: achievement.achieved
                      ? cs.onSurface
                      : cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const _Details(this.achievement, this.onShare);

  final KoloAchievement achievement;
  final ValueChanged<KoloAchievement> onShare;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final t = KoloLocalizations.of(context);
    final KoloAchievement(:progress, :progressText) = achievement;

    return Dialog(
      insetPadding: const EdgeInsets.all(KoloSpace.md),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(KoloSpace.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(child: _Medal(achievement)),
            const SizedBox(height: KoloSpace.md),
            Text(
              achievement.title,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: KoloSpace.sm),
            Text(
              achievement.description,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            if (achievement.achieved) ...[
              const SizedBox(height: KoloSpace.md),
              Text(
                t.achievementCompleted,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: context.koloColors.accent,
                ),
              ),
              const SizedBox(height: KoloSpace.md),
              FilledButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  onShare(achievement);
                },
                icon: Icon(Icons.adaptive.share_rounded),
                label: Text(t.share),
              ),
            ] else if (progress != null) ...[
              const SizedBox(height: KoloSpace.md),
              ClipRRect(
                borderRadius: KoloRadius.mark,
                child: LinearProgressIndicator(value: progress, minHeight: 8),
              ),
              if (progressText != null) ...[
                const SizedBox(height: KoloSpace.sm),
                Text(
                  progressText,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

/// Shows what was just earned, a page each.
class KoloAchievementUnlockScreen extends StatefulWidget {
  const KoloAchievementUnlockScreen({
    super.key,
    required this.achievements,
    required this.onShare,
    required this.onViewAll,
  });

  final List<KoloAchievement> achievements;
  final ValueChanged<KoloAchievement> onShare;
  final VoidCallback onViewAll;

  @override
  State<KoloAchievementUnlockScreen> createState() =>
      _KoloAchievementUnlockScreenState();
}

class _KoloAchievementUnlockScreenState
    extends State<KoloAchievementUnlockScreen> {
  final _pages = PageController();
  var _index = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = KoloLocalizations.of(context);
    final total = widget.achievements.length;

    return Scaffold(
      bottomNavigationBar: KoloBottomAction(
        icon: Icons.adaptive.share_rounded,
        label: t.share,
        onPressed: () => widget.onShare(widget.achievements[_index]),
        secondary: TextButton(
          onPressed: widget.onViewAll,
          child: Text(t.viewAllAchievements),
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.all(KoloSpace.md),
          child: Column(
            children: [
              Row(
                children: [
                  const SizedBox(width: 48),
                  Expanded(
                    child: total > 1
                        ? KoloPageDots(count: total, index: _index)
                        : const SizedBox.shrink(),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).closeButtonTooltip,
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pages,
                  itemCount: total,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemBuilder: (context, i) => _Page(widget.achievements[i]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Page extends StatelessWidget {
  const _Page(this.achievement);

  final KoloAchievement achievement;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        child: SizedBox(
          width: koloMaxContentWidth,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(KoloSpace.lg),
              child: Column(
                children: [
                  _Medal(achievement, size: 120),
                  const SizedBox(height: KoloSpace.md),
                  Text(
                    KoloLocalizations.of(context).achievementUnlocked,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: context.koloColors.accent,
                    ),
                  ),
                  const SizedBox(height: KoloSpace.sm),
                  Text(
                    achievement.title,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium,
                  ),
                  const SizedBox(height: KoloSpace.sm),
                  Text(
                    achievement.description,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
