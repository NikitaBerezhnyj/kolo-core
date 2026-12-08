import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kolo_app/kolo_app.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<SharedPreferences> prefsWith(Map<String, Object> values) {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}

ProviderContainer containerFor(SharedPreferences prefs) {
  final container = ProviderContainer(
    overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  void systemLanguage(String code) {
    binding.platformDispatcher.localeTestValue = Locale(code);
    addTearDown(binding.platformDispatcher.clearLocaleTestValue);
  }

  test('theme mode survives a restart', () async {
    final prefs = await prefsWith({});
    expect(containerFor(prefs).read(themeModeProvider), ThemeMode.system);

    await containerFor(
      prefs,
    ).read(themeModeProvider.notifier).set(ThemeMode.dark);

    expect(containerFor(prefs).read(themeModeProvider), ThemeMode.dark);
  });

  test('first launch keeps the system language', () async {
    systemLanguage('uk');
    final prefs = await prefsWith({});
    expect(containerFor(prefs).read(localeProvider), const Locale('uk'));

    systemLanguage('fr');
    expect(containerFor(prefs).read(localeProvider), const Locale('uk'));
  });

  test('an unsupported system language falls back to English', () async {
    systemLanguage('de');
    final prefs = await prefsWith({});
    expect(containerFor(prefs).read(localeProvider), const Locale('en'));
  });

  test('reading the language outside the app saves nothing', () async {
    systemLanguage('fr');
    final prefs = await prefsWith({});
    expect(koloLanguageCode(prefs), 'fr');
    expect(prefs.getString('locale'), isNull);
  });

  testWidgets('settings fit a narrow phone at double text size', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final prefs = await prefsWith({'locale': 'uk'});

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
        child: const KoloApp(
          title: 'Test',
          seed: Colors.indigo,
          home: KoloSettingsScreen(),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('settings change the running app', (tester) async {
    tester.view.physicalSize = const Size(400, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final prefs = await prefsWith({'locale': 'en'});

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
        child: const KoloApp(
          title: 'Test',
          seed: Colors.indigo,
          home: KoloSettingsScreen(),
        ),
      ),
    );

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(KoloSettingsScreen));
    expect(Theme.of(context).brightness, Brightness.dark);

    await tester.tap(find.text('Українська'));
    await tester.pumpAndSettle();
    expect(find.text('Налаштування'), findsOneWidget);
    expect(prefs.getString('theme'), 'dark');
    expect(prefs.getString('locale'), 'uk');
  });
}
