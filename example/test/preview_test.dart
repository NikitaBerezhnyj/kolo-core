// Renders the gallery to docs/*.png:
// flutter test test/preview_test.dart --update-goldens --run-skipped
@Tags(['preview'])
library;

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kolo_app/kolo_app.dart';
import 'package:kolo_gallery/gallery.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> loadFonts() async {
  final dir =
      '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
  Future<ByteData> read(String name) async =>
      ByteData.sublistView(await File('$dir/$name').readAsBytes());
  final roboto = FontLoader('Roboto');
  for (final weight in ['Regular', 'Medium', 'Bold', 'Black']) {
    roboto.addFont(read('Roboto-$weight.ttf'));
  }
  await roboto.load();
  await (FontLoader(
    'MaterialIcons',
  )..addFont(read('MaterialIcons-Regular.otf'))).load();
}

void main() {
  setUpAll(loadFonts);

  Future<void> shoot(
    WidgetTester tester,
    String name,
    Size phone,
    List<(GallerySeed, Brightness, Widget)> screens,
  ) async {
    tester.view.physicalSize = Size(phone.width * screens.length, phone.height);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'locale': 'uk'});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            children: [
              for (final (app, brightness, screen) in screens)
                SizedBox.fromSize(
                  size: phone,
                  child: MaterialApp(
                    debugShowCheckedModeBanner: false,
                    theme: koloTheme(seed: app.seed, brightness: brightness),
                    locale: const Locale('uk'),
                    supportedLocales: KoloLocalizations.supportedLocales,
                    localizationsDelegates: const [
                      KoloLocalizations.delegate,
                      ...GlobalMaterialLocalizations.delegates,
                    ],
                    builder: (context, child) => MediaQuery(
                      data: MediaQueryData(
                        size: phone,
                        disableAnimations: true,
                      ),
                      child: child!,
                    ),
                    home: screen,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(Row).first,
      matchesGoldenFile('../../docs/$name.png'),
    );
  }

  for (final brightness in Brightness.values) {
    testWidgets('gallery ${brightness.name}', (tester) async {
      await shoot(tester, 'gallery-${brightness.name}', const Size(400, 1800), [
        for (final app in GallerySeed.values)
          (app, brightness, GalleryScreen(app: app, onApp: (_) {})),
      ]);
    });
  }

  testWidgets('achievement unlock', (tester) async {
    await shoot(tester, 'unlock', const Size(400, 720), [
      for (final brightness in Brightness.values)
        (
          GallerySeed.bloody,
          brightness,
          KoloAchievementUnlockScreen(
            achievements: galleryAchievements,
            onShare: (_) {},
            onViewAll: () {},
          ),
        ),
    ]);
  });

  testWidgets('settings', (tester) async {
    await shoot(tester, 'settings', const Size(400, 720), [
      for (final brightness in Brightness.values)
        (GallerySeed.pedali, brightness, const KoloSettingsScreen()),
    ]);
  });
}
