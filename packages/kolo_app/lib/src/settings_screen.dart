import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kolo_ui/kolo_ui.dart';

import 'preferences.dart';

/// Settings of every app: theme and language first, then its own [sections].
class KoloSettingsScreen extends ConsumerWidget {
  const KoloSettingsScreen({super.key, this.sections = const []});

  final List<Widget> sections;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = KoloLocalizations.of(context);
    final selectedMode = ref.watch(themeModeProvider);
    final language = ref.watch(localeProvider).languageCode;
    final side = koloSidePadding(MediaQuery.sizeOf(context).width);

    return Scaffold(
      appBar: KoloAppBar(title: t.settingsTitle),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          side,
          KoloSpace.sm,
          side,
          KoloSpace.lg + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          KoloSection(
            title: t.themeLabel,
            children: [
              Padding(
                padding: const EdgeInsets.all(KoloSpace.md),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final (mode, label) in [
                      (ThemeMode.system, t.themeSystem),
                      (ThemeMode.light, t.themeLight),
                      (ThemeMode.dark, t.themeDark),
                    ])
                      Expanded(
                        child: _ThemeOption(
                          mode: mode,
                          label: label,
                          selected: mode == selectedMode,
                          onTap: () =>
                              ref.read(themeModeProvider.notifier).set(mode),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: KoloSpace.md),
          KoloSection(
            title: t.languageLabel,
            children: [
              for (final MapEntry(key: code, value: name)
                  in koloLanguages.entries)
                ListTile(
                  title: Text(name),
                  selected: code == language,
                  trailing: code == language
                      ? const Icon(Icons.check_rounded)
                      : null,
                  onTap: () =>
                      ref.read(localeProvider.notifier).set(Locale(code)),
                ),
            ],
          ),
          for (final section in sections) ...[
            const SizedBox(height: KoloSpace.md),
            section,
          ],
        ],
      ),
    );
  }
}

class _ThemeOption extends StatelessWidget {
  const _ThemeOption({
    required this.mode,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final ThemeMode mode;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    Color ground(Brightness brightness) => koloTheme(
      seed: context.koloColors.seed,
      brightness: brightness,
    ).scaffoldBackgroundColor;
    final light = ground(Brightness.light);
    final dark = ground(Brightness.dark);

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: KoloRadius.inner,
        child: Padding(
          padding: const EdgeInsets.all(KoloSpace.xs),
          child: Column(
            children: [
              Container(
                width: 56,
                height: 56,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? cs.primary : Colors.transparent,
                    width: 3,
                  ),
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: cs.outline),
                    // The system choice is half light, half dark.
                    gradient: LinearGradient(
                      colors: switch (mode) {
                        ThemeMode.light => [light, light],
                        ThemeMode.dark => [dark, dark],
                        ThemeMode.system => [light, light, dark, dark],
                      },
                      stops: mode == ThemeMode.system
                          ? const [0, 0.5, 0.5, 1]
                          : null,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: KoloSpace.sm),
              // One word per option: shrink it rather than break it.
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: selected ? context.koloColors.accent : cs.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
