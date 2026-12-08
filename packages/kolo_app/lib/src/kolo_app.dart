import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:kolo_ui/kolo_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'preferences.dart';

/// Starts a Kolo app: portrait, preferences loaded, no silent provider retries.
Future<void> runKoloApp(
  Widget app, {
  List<Override> overrides = const [],
}) async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final prefs = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [sharedPrefsProvider.overrideWithValue(prefs), ...overrides],
      child: app,
    ),
  );
}

class KoloApp extends ConsumerWidget {
  const KoloApp({
    super.key,
    required this.title,
    required this.seed,
    required this.home,
    this.localizationsDelegates = const [],
    this.themeExtensions,
    this.navigatorObservers = const [],
    this.builder,
  });

  final String title;
  final Color seed;
  final Widget home;

  /// The app's own strings; Material and Kolo delegates are already included.
  final List<LocalizationsDelegate<dynamic>> localizationsDelegates;

  /// The app's domain colors for each brightness.
  final List<ThemeExtension<dynamic>> Function(Brightness)? themeExtensions;
  final List<NavigatorObserver> navigatorObservers;
  final TransitionBuilder? builder;

  ThemeData _theme(Brightness brightness) => koloTheme(
    seed: seed,
    brightness: brightness,
    extensions: themeExtensions?.call(brightness) ?? const [],
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: title,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: ref.watch(themeModeProvider),
      locale: ref.watch(localeProvider),
      supportedLocales: [for (final code in koloLanguages.keys) Locale(code)],
      localizationsDelegates: [
        ...localizationsDelegates,
        KoloLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      navigatorObservers: navigatorObservers,
      builder: builder,
      home: home,
    );
  }
}
