import 'package:flutter/material.dart' show Locale, ThemeMode, WidgetsBinding;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Supported languages, each under its own name.
const koloLanguages = {
  'en': 'English',
  'uk': 'Українська',
  'es': 'Español',
  'fr': 'Français',
};

/// Overridden with the loaded instance by `runKoloApp`.
final sharedPrefsProvider = Provider<SharedPreferences>(
  (ref) => throw StateError('sharedPrefsProvider is not overridden'),
);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  static const _key = 'theme';

  @override
  ThemeMode build() {
    final saved = ref.read(sharedPrefsProvider).getString(_key);
    return ThemeMode.values.asNameMap()[saved] ?? ThemeMode.system;
  }

  Future<void> set(ThemeMode mode) async {
    state = mode;
    await ref.read(sharedPrefsProvider).setString(_key, mode.name);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

/// The system language is taken once, at first launch, and then kept.
const _localeKey = 'locale';

/// The app's language where there is no `ref`, such as a background callback:
/// the saved choice, else the system language when supported, else English.
String koloLanguageCode(SharedPreferences prefs) {
  final saved = prefs.getString(_localeKey);
  if (koloLanguages.containsKey(saved)) return saved!;

  final system = WidgetsBinding.instance.platformDispatcher.locale.languageCode;
  return koloLanguages.containsKey(system) ? system : 'en';
}

class LocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() {
    final prefs = ref.read(sharedPrefsProvider);
    final code = koloLanguageCode(prefs);
    // Kept, so a later change of the system language does not switch the app.
    if (prefs.getString(_localeKey) != code) prefs.setString(_localeKey, code);
    return Locale(code);
  }

  Future<void> set(Locale locale) async {
    state = locale;
    await ref
        .read(sharedPrefsProvider)
        .setString(_localeKey, locale.languageCode);
  }
}

final localeProvider = NotifierProvider<LocaleNotifier, Locale>(
  LocaleNotifier.new,
);
