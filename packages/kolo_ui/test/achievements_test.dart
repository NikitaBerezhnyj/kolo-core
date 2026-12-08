import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kolo_ui/kolo_ui.dart';

import 'widgets_test.dart' show host;

const earned = KoloAchievement(
  icon: Icons.route_rounded,
  title: '10 km',
  description: 'Ride 10 km at once',
  achieved: true,
);

const locked = KoloAchievement(
  icon: Icons.route_rounded,
  title: '100 km',
  description: 'Ride 100 km at once',
  achieved: false,
  badge: '100',
  progress: 0.4,
  progressText: '40 of 100 km',
);

void main() {
  testWidgets('details share what is earned and show the rest as progress', (
    tester,
  ) async {
    final shared = <KoloAchievement>[];
    await tester.pumpWidget(
      host(
        KoloAchievementSection(
          title: 'Distance',
          achievements: const [earned, locked],
          onShare: shared.add,
        ),
      ),
    );

    expect(find.text('100'), findsOneWidget);
    await tester.tap(find.text('100 km'));
    await tester.pumpAndSettle();
    expect(find.text('100'), findsNWidgets(2));
    expect(find.text('40 of 100 km'), findsOneWidget);
    expect(find.text('Share'), findsNothing);

    await tester.tapAt(Offset.zero);
    await tester.pumpAndSettle();
    await tester.tap(find.text('10 km'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Share'));
    await tester.pumpAndSettle();

    expect(shared, [earned]);
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('the unlock screen shares the open page', (tester) async {
    final shared = <KoloAchievement>[];
    var viewed = 0;
    await tester.pumpWidget(
      host(
        KoloAchievementUnlockScreen(
          achievements: const [earned, locked],
          onShare: shared.add,
          onViewAll: () => viewed++,
        ),
      ),
    );

    await tester.drag(find.byType(PageView), const Offset(-600, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Share'));
    await tester.tap(find.text('All achievements'));

    expect(shared, [locked]);
    expect(viewed, 1);
  });

  testWidgets('both fit a narrow phone at double text size', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      host(
        SingleChildScrollView(
          child: KoloAchievementSection(
            title: 'Distance',
            achievements: const [earned, locked],
            onShare: (_) {},
          ),
        ),
        language: 'uk',
      ),
    );
    await tester.tap(find.text('100 km'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      host(
        KoloAchievementUnlockScreen(
          achievements: const [earned, locked],
          onShare: (_) {},
          onViewAll: () {},
        ),
        language: 'uk',
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
