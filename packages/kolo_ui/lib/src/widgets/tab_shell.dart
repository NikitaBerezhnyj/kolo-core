import 'dart:math';

import 'package:flutter/material.dart';

import '../tokens.dart';

/// The home of an app with tabs: a navigation bar, or a rail from
/// [koloMediumWidth]. Every tab keeps its state, and back returns to the first
/// tab before it leaves the app. Each screen brings its own [Scaffold].
class KoloTabShell extends StatelessWidget {
  const KoloTabShell({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<({IconData icon, String label, Widget screen})> tabs;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final wide = media.size.width >= koloMediumWidth;
    final body = IndexedStack(
      index: selectedIndex,
      // Every Scaffold shows the current snackbar, so only the visible one may
      // offer its hero.
      children: [
        for (final (i, tab) in tabs.indexed)
          HeroMode(enabled: i == selectedIndex, child: tab.screen),
      ],
    );

    // Not a Scaffold: snackbars then go to the Scaffold of the tab and clear
    // its bottom action, from whichever screen they were sent.
    return PopScope(
      canPop: selectedIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) onSelected(0);
      },
      child: Material(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: wide ? _besideRail(body) : _aboveBar(context, body),
      ),
    );
  }

  Widget _besideRail(Widget body) => Row(
    children: [
      NavigationRail(
        selectedIndex: selectedIndex,
        onDestinationSelected: onSelected,
        labelType: NavigationRailLabelType.all,
        destinations: [
          for (final tab in tabs)
            NavigationRailDestination(
              icon: Icon(tab.icon),
              label: Text(tab.label),
            ),
        ],
      ),
      // Tabs size their side padding from MediaQuery, which would otherwise
      // still count the rail.
      Expanded(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final media = MediaQuery.of(context);

            return MediaQuery(
              data: media.copyWith(
                size: Size(constraints.maxWidth, media.size.height),
              ),
              child: body,
            );
          },
        ),
      ),
    ],
  );

  Widget _aboveBar(BuildContext context, Widget body) {
    final media = MediaQuery.of(context);
    // The default height of a Material 3 NavigationBar.
    final barHeight =
        (NavigationBarTheme.of(context).height ?? 80) + media.padding.bottom;

    return Column(
      children: [
        // As the body of a Scaffold would, the tab ends at an open keyboard,
        // less the part of it that is over the bar.
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              bottom: max(0, media.viewInsets.bottom - barHeight),
            ),
            child: MediaQuery(
              data: media
                  .removePadding(removeBottom: true)
                  .removeViewInsets(removeBottom: true),
              child: body,
            ),
          ),
        ),
        NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: onSelected,
          destinations: [
            for (final tab in tabs)
              NavigationDestination(icon: Icon(tab.icon), label: tab.label),
          ],
        ),
      ],
    );
  }
}
