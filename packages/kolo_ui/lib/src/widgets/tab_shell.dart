import 'package:flutter/material.dart';

import '../tokens.dart';

/// The home of an app with tabs: a navigation bar, or a rail from
/// [koloMediumWidth]. Every tab keeps its state, and back returns to the first
/// tab before it leaves the app.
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
    final wide = MediaQuery.sizeOf(context).width >= koloMediumWidth;
    final body = IndexedStack(
      index: selectedIndex,
      children: [for (final tab in tabs) tab.screen],
    );

    return PopScope(
      canPop: selectedIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) onSelected(0);
      },
      child: Scaffold(
        body: wide
            ? Row(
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
                  // Tabs size their side padding from MediaQuery, which would
                  // otherwise still count the rail.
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
              )
            : body,
        bottomNavigationBar: wide
            ? null
            : NavigationBar(
                selectedIndex: selectedIndex,
                onDestinationSelected: onSelected,
                destinations: [
                  for (final tab in tabs)
                    NavigationDestination(
                      icon: Icon(tab.icon),
                      label: tab.label,
                    ),
                ],
              ),
      ),
    );
  }
}
