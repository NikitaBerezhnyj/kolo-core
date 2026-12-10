import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kolo_ui/kolo_ui.dart';

const seeds = {
  'Bloody': Color(0xFFE53935),
  'Journi': Color(0xFF5C6BC0),
  'Pedali': Color(0xFFEF6C00),
  'Daili': Color(0xFF006A63),
};

double contrast(Color a, Color b) {
  final x = a.computeLuminance() + 0.05;
  final y = b.computeLuminance() + 0.05;
  return x > y ? x / y : y / x;
}

void main() {
  for (final MapEntry(key: app, value: seed) in seeds.entries) {
    for (final brightness in Brightness.values) {
      test('$app ${brightness.name}: text is readable', () {
        final theme = koloTheme(seed: seed, brightness: brightness);
        final cs = theme.colorScheme;
        final kolo = theme.extension<KoloColors>()!;
        final card = theme.cardTheme.color!;
        final ground = theme.scaffoldBackgroundColor;
        for (final (name, fg, bg) in [
          ('tonal button', cs.onSecondaryContainer, cs.secondaryContainer),
          ('muted on card', cs.onSurfaceVariant, card),
          ('muted on ground', cs.onSurfaceVariant, ground),
          ('section title', kolo.accent, ground),
          ('accent on card', kolo.accent, card),
          ('success on card', kolo.success, card),
          ('warning on card', kolo.warning, card),
          ('error on card', cs.error, card),
        ]) {
          expect(contrast(fg, bg), greaterThanOrEqualTo(4.5), reason: name);
        }
        // Pedali's orange keeps the icon's white label, below the text minimum
        // by choice.
        final warm = app == 'Pedali';
        expect(
          contrast(cs.onPrimary, cs.primary),
          greaterThanOrEqualTo(warm ? 3 : 4.5),
          reason: 'primary button',
        );
        if (warm) expect(cs.primary, seed);
      });
    }
  }

  testWidgets('a floating label stays inside its field', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: koloTheme(seed: seeds['Bloody']!, brightness: Brightness.light),
        home: const Material(
          child: Center(
            child: TextField(decoration: InputDecoration(labelText: 'Name')),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();

    expect(
      tester.getTopLeft(find.text('Name')).dy,
      greaterThanOrEqualTo(tester.getTopLeft(find.byType(TextField)).dy),
    );
  });

  test('an app adds its colors without losing the shared ones', () {
    final theme = koloTheme(
      seed: seeds['Pedali']!,
      brightness: Brightness.light,
      extensions: const [_Route()],
    );
    expect(theme.extension<_Route>(), isNotNull);
    expect(theme.extension<KoloColors>(), isNotNull);
  });
}

class _Route extends ThemeExtension<_Route> {
  const _Route();

  @override
  _Route copyWith() => this;

  @override
  _Route lerp(_Route? other, double t) => this;
}
