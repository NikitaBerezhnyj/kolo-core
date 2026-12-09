import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kolo_ui/kolo_ui.dart';

Widget host(Widget child, {String language = 'en'}) => MaterialApp(
  theme: koloTheme(seed: Colors.indigo, brightness: Brightness.light),
  locale: Locale(language),
  supportedLocales: KoloLocalizations.supportedLocales,
  localizationsDelegates: const [
    KoloLocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ],
  home: Scaffold(body: child),
);

void main() {
  testWidgets('confirm is true only for the confirm button', (tester) async {
    final answers = <bool>[];
    await tester.pumpWidget(
      host(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async => answers.add(
              await showKoloConfirm(
                context,
                title: 'Sure?',
                confirmLabel: 'Yes',
              ),
            ),
            child: const Text('ask'),
          ),
        ),
      ),
    );

    for (final button in ['Yes', 'Cancel']) {
      await tester.tap(find.text('ask'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(button));
      await tester.pumpAndSettle();
    }

    expect(answers, [true, false]);
  });

  testWidgets('page dots say which page is open', (tester) async {
    await tester.pumpWidget(host(const KoloPageDots(count: 3, index: 1)));
    expect(find.bySemanticsLabel('2 / 3'), findsOneWidget);
    expect(find.byType(AnimatedContainer), findsNWidgets(3));
  });

  testWidgets('the header takes a field instead of a title', (tester) async {
    await tester.pumpWidget(
      host(const Scaffold(appBar: KoloAppBar(content: TextField()))),
    );
    await tester.enterText(find.byType(TextField), 'rain');
    expect(find.text('rain'), findsOneWidget);
  });

  testWidgets('the list skeleton fits a short space', (tester) async {
    await tester.pumpWidget(
      host(const SizedBox(height: 100, child: KoloListSkeleton())),
    );
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      host(ListView(children: const [KoloListSkeleton()])),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('error state retries, in the chosen language', (tester) async {
    var retries = 0;
    await tester.pumpWidget(
      host(KoloErrorState(onRetry: () => retries++), language: 'uk'),
    );
    await tester.tap(find.text('Спробувати ще'));
    expect(retries, 1);
  });

  testWidgets('offer card accepts or declines, and shows its extra', (
    tester,
  ) async {
    final taps = <String>[];
    await tester.pumpWidget(
      host(
        KoloOfferCard(
          icon: Icons.lock_outline_rounded,
          title: 'Lock',
          body: 'Protect it',
          acceptLabel: 'Set',
          onAccept: () => taps.add('accept'),
          declineLabel: 'Later',
          onDecline: () => taps.add('decline'),
          extra: const Text('chip'),
        ),
      ),
    );
    expect(find.text('chip'), findsOneWidget);
    await tester.tap(find.text('Set'));
    await tester.tap(find.text('Later'));
    expect(taps, ['accept', 'decline']);
  });
}
