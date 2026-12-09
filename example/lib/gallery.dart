import 'package:flutter/material.dart';
import 'package:kolo_app/kolo_app.dart';

enum GallerySeed {
  bloody('Bloody', Color(0xFFE53935), Icons.water_drop_rounded),
  journi('Journi', Color(0xFF5C6BC0), Icons.menu_book_rounded),
  pedali('Pedali', Color(0xFFEF6C00), Icons.directions_bike_rounded),
  daili('Daili', Color(0xFF006A63), Icons.event_note_rounded);

  const GallerySeed(this.label, this.seed, this.icon);

  final String label;
  final Color seed;
  final IconData icon;
}

const galleryAchievements = [
  KoloAchievement(
    icon: Icons.route_rounded,
    title: 'First one',
    description: 'Earned and ready to share.',
    achieved: true,
    badge: '1',
  ),
  KoloAchievement(
    icon: Icons.timer_rounded,
    title: 'Ten in a row',
    description: 'Still on the way.',
    achieved: false,
    badge: '10',
    progress: 0.6,
    progressText: '6 of 10',
  ),
  KoloAchievement(
    icon: Icons.emoji_events_rounded,
    title: 'Hundred',
    description: 'Still on the way.',
    achieved: false,
    badge: '100',
  ),
];

class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key, required this.app, required this.onApp});

  final GallerySeed app;
  final ValueChanged<GallerySeed> onApp;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      appBar: KoloAppBar(
        title: app.label,
        mark: KoloMark(app.icon, size: 32, filled: true),
        actions: [
          IconButton(
            tooltip: KoloLocalizations.of(context).settingsTitle,
            icon: const Icon(Icons.settings_rounded),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const KoloSettingsScreen(),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: KoloBottomAction(
        label: 'Main action',
        icon: Icons.add_rounded,
        onPressed: () => showKoloConfirm(
          context,
          title: 'Delete this?',
          message: 'It cannot be brought back.',
          confirmLabel: KoloLocalizations.of(context).delete,
          destructive: true,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(KoloSpace.md),
        children: [
          Wrap(
            spacing: KoloSpace.sm,
            children: [
              for (final other in GallerySeed.values)
                ChoiceChip(
                  label: Text(other.label),
                  selected: other == app,
                  onSelected: (_) => onApp(other),
                ),
            ],
          ),
          const SizedBox(height: KoloSpace.md),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(KoloSpace.lg),
              child: Column(
                children: [
                  Text(
                    '42',
                    style: theme.textTheme.displayLarge?.copyWith(
                      color: cs.primary,
                    ),
                  ),
                  Text('days to go', style: theme.textTheme.titleMedium),
                  const SizedBox(height: KoloSpace.md),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (var i = 0; i < 6; i++)
                        KoloMark(Icons.check_rounded, size: 36, filled: i < 4),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: KoloSpace.md),
          KoloSection(
            title: 'Section',
            children: [
              const ListTile(
                leading: Icon(Icons.history_rounded),
                title: Text('A row that opens something'),
                subtitle: Text('Second line of detail'),
                trailing: Icon(Icons.chevron_right_rounded),
              ),
              SwitchListTile(
                title: const Text('A setting'),
                value: true,
                onChanged: (_) {},
              ),
            ],
          ),
          const SizedBox(height: KoloSpace.md),
          KoloAchievementSection(
            title: 'Achievements',
            achievements: galleryAchievements,
            onShare: (_) {},
          ),
          Center(
            child: TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => KoloAchievementUnlockScreen(
                    achievements: galleryAchievements,
                    onShare: (_) {},
                    onViewAll: () {},
                  ),
                ),
              ),
              child: const Text('Show the unlock screen'),
            ),
          ),
          const SizedBox(height: KoloSpace.md),
          const TextField(decoration: InputDecoration(labelText: 'Name')),
          const SizedBox(height: KoloSpace.md),
          Wrap(
            spacing: KoloSpace.sm,
            runSpacing: KoloSpace.sm,
            children: [
              FilledButton(onPressed: () {}, child: const Text('Filled')),
              FilledButton.tonal(onPressed: () {}, child: const Text('Tonal')),
              OutlinedButton(onPressed: () {}, child: const Text('Outlined')),
              TextButton(onPressed: () {}, child: const Text('Text')),
              const FilledButton(onPressed: null, child: Text('Disabled')),
            ],
          ),
          const SizedBox(height: KoloSpace.md),
          Wrap(
            spacing: KoloSpace.md,
            runSpacing: KoloSpace.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('Done', style: TextStyle(color: context.koloColors.success)),
              Text(
                'Careful',
                style: TextStyle(color: context.koloColors.warning),
              ),
              Text('Failed', style: TextStyle(color: cs.error)),
              const KoloSkeleton(width: 96, height: 16),
            ],
          ),
          KoloOfferCard(
            icon: app.icon,
            title: 'An optional suggestion',
            body: 'Says what it is for; the buttons take it or put it aside.',
            acceptLabel: 'Do it',
            onAccept: () {},
            declineLabel: 'Not now',
            onDecline: () {},
          ),
          KoloEmptyState(
            icon: app.icon,
            title: 'Nothing here yet',
            message: 'What you add will appear in this list.',
            action: FilledButton.tonal(
              onPressed: () {},
              child: const Text('Add the first one'),
            ),
          ),
          KoloErrorState(onRetry: () {}),
        ],
      ),
    );
  }
}
