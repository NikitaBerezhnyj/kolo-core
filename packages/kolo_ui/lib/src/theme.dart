import 'package:flutter/material.dart';

import 'tokens.dart';

@immutable
class KoloColors extends ThemeExtension<KoloColors> {
  const KoloColors({
    required this.seed,
    required this.accent,
    required this.success,
    required this.warning,
  });

  final Color seed;

  /// The accent for text: `primary`, or darker where `primary` is only a fill.
  final Color accent;
  final Color success;
  final Color warning;

  @override
  KoloColors copyWith({
    Color? seed,
    Color? accent,
    Color? success,
    Color? warning,
  }) => KoloColors(
    seed: seed ?? this.seed,
    accent: accent ?? this.accent,
    success: success ?? this.success,
    warning: warning ?? this.warning,
  );

  @override
  KoloColors lerp(KoloColors? other, double t) => other == null
      ? this
      : KoloColors(
          seed: Color.lerp(seed, other.seed, t)!,
          accent: Color.lerp(accent, other.accent, t)!,
          success: Color.lerp(success, other.success, t)!,
          warning: Color.lerp(warning, other.warning, t)!,
        );
}

extension KoloThemeContext on BuildContext {
  KoloColors get koloColors => Theme.of(this).extension<KoloColors>()!;
}

final _cache = <(Color, Brightness), ThemeData>{};

/// The one theme of the ecosystem. An app chooses [seed] and nothing else;
/// [extensions] carry its own domain colors.
ThemeData koloTheme({
  required Color seed,
  required Brightness brightness,
  List<ThemeExtension<dynamic>> extensions = const [],
}) {
  // Deriving a scheme takes milliseconds and the theme is read on rebuilds.
  final base = _cache.putIfAbsent((
    seed,
    brightness,
  ), () => _build(seed, brightness));
  return extensions.isEmpty
      ? base
      : base.copyWith(extensions: [...base.extensions.values, ...extensions]);
}

/// Orange and amber darkened to hold white text turn brown, so such a seed
/// fills as itself.
bool _isWarm(Color seed) {
  final hue = HSLColor.fromColor(seed).hue;
  return hue >= 15 && hue <= 60;
}

/// The accent is the seed's; everything it sits on is the same in every app.
ColorScheme _scheme(Color seed, Brightness brightness) {
  // Fidelity keeps the brand's saturation in the accent, but makes containers
  // as loud as buttons, so those come from the calmer default variant.
  final accent = ColorScheme.fromSeed(
    seedColor: seed,
    brightness: brightness,
    dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
  );
  final calm = ColorScheme.fromSeed(seedColor: seed, brightness: brightness);
  final light = brightness == Brightness.light;
  Color neutral(int onLight, int onDark) => Color(light ? onLight : onDark);

  return accent.copyWith(
    primary: _isWarm(seed) ? seed : null,
    onPrimary: _isWarm(seed) ? Colors.white : null,
    primaryContainer: calm.primaryContainer,
    onPrimaryContainer: calm.onPrimaryContainer,
    secondaryContainer: calm.secondaryContainer,
    onSecondaryContainer: calm.onSecondaryContainer,
    surface: neutral(0xFFF3F3F5, 0xFF121316),
    surfaceDim: neutral(0xFFDCDCE0, 0xFF121316),
    surfaceBright: neutral(0xFFFFFFFF, 0xFF38393E),
    surfaceContainerLowest: neutral(0xFFFFFFFF, 0xFF0D0E10),
    surfaceContainerLow: neutral(0xFFFFFFFF, 0xFF1A1B1F),
    surfaceContainer: neutral(0xFFEBEBEE, 0xFF1F2024),
    surfaceContainerHigh: neutral(0xFFFFFFFF, 0xFF222328),
    surfaceContainerHighest: neutral(0xFFE5E5E9, 0xFF2E2F35),
    onSurface: neutral(0xFF1B1B1F, 0xFFE4E4E8),
    onSurfaceVariant: neutral(0xFF48484F, 0xFFC4C4CC),
    outline: neutral(0xFF75757D, 0xFF8E8E96),
    outlineVariant: neutral(0xFFD4D4DA, 0xFF3F4047),
    surfaceTint: Colors.transparent,
  );
}

ThemeData _build(Color seed, Brightness brightness) {
  final cs = _scheme(seed, brightness);
  final light = brightness == Brightness.light;
  final ground = cs.surface;
  final card = cs.surfaceContainerHigh;

  final accent = _isWarm(seed) && light
      ? Color.lerp(seed, Colors.black, 0.25)!
      : cs.primary;

  final base = ThemeData(colorScheme: cs);
  final t = base.textTheme;
  TextStyle number(TextStyle s) => s.copyWith(
    fontWeight: FontWeight.w800,
    letterSpacing: -1,
    fontFeatures: koloTabularFigures,
  );
  TextStyle strong(TextStyle s) => s.copyWith(fontWeight: FontWeight.w600);
  final text = t.copyWith(
    displayLarge: number(t.displayLarge!),
    displayMedium: number(t.displayMedium!),
    displaySmall: number(t.displaySmall!),
    headlineMedium: strong(t.headlineMedium!),
    headlineSmall: strong(t.headlineSmall!),
    titleLarge: strong(t.titleLarge!),
    titleMedium: strong(t.titleMedium!),
    titleSmall: strong(t.titleSmall!),
  );

  const buttonSize = Size(64, 48);
  // Keeps a label that wraps at large text sizes off the rounded edge.
  const buttonPadding = EdgeInsets.symmetric(horizontal: 24, vertical: 10);
  const containerShape = RoundedRectangleBorder(
    borderRadius: KoloRadius.container,
  );
  // An outline border would put the floating label across the edge of the fill.
  UnderlineInputBorder inputBorder(BorderSide side) =>
      UnderlineInputBorder(borderRadius: KoloRadius.inner, borderSide: side);

  return base.copyWith(
    textTheme: text,
    scaffoldBackgroundColor: ground,
    extensions: [
      KoloColors(
        seed: seed,
        accent: accent,
        success: light ? const Color(0xFF2E7D32) : const Color(0xFF81C784),
        warning: light ? const Color(0xFF8A5100) : const Color(0xFFFFB74D),
      ),
    ],
    appBarTheme: AppBarTheme(
      backgroundColor: ground,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: card,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: containerShape,
    ),
    dialogTheme: const DialogThemeData(shape: containerShape),
    bottomSheetTheme: const BottomSheetThemeData(
      showDragHandle: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: buttonSize,
        padding: buttonPadding,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: accent,
        minimumSize: buttonSize,
        padding: buttonPadding,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: accent,
        minimumSize: buttonSize,
        padding: buttonPadding,
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      elevation: 0,
      focusElevation: 0,
      hoverElevation: 0,
      highlightElevation: 0,
      backgroundColor: cs.primary,
      foregroundColor: cs.onPrimary,
      shape: const StadiumBorder(),
    ),
    chipTheme: const ChipThemeData(shape: StadiumBorder()),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: cs.surfaceContainerHighest,
      border: inputBorder(BorderSide.none),
      enabledBorder: inputBorder(BorderSide.none),
      focusedBorder: inputBorder(BorderSide(color: cs.primary, width: 2)),
      errorBorder: inputBorder(BorderSide(color: cs.error)),
      focusedErrorBorder: inputBorder(BorderSide(color: cs.error, width: 2)),
    ),
    listTileTheme: ListTileThemeData(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      selectedColor: accent,
    ),
    dividerTheme: DividerThemeData(color: cs.outlineVariant, space: 1),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: KoloRadius.inner),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: cs.surfaceContainer,
      elevation: 0,
    ),
  );
}
