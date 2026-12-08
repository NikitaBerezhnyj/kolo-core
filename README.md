# Kolo Core

Shared Flutter packages of the Kolo apps (Bloody, Journi, Pedali, Daili).

| Package             | Holds                                          |
| ------------------- | ---------------------------------------------- |
| `packages/kolo_ui`  | theme, tokens, base widgets, shared strings    |
| `packages/kolo_app` | startup, theme mode, language, settings screen |

The look and the rules for building on it are in [DESIGN.md](DESIGN.md).

## Use in an app

```yaml
dependencies:
  kolo_app:
    git:
      url: https://github.com/NikitaBerezhnyj/kolo-core.git
      path: packages/kolo_app
      ref: v0.2.0
```

```dart
void main() => runKoloApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => const KoloApp(
    title: 'My app',
    seed: Color(0xFF5C6BC0),
    localizationsDelegates: [AppLocalizations.delegate],
    home: HomeScreen(),
  );
}
```

`package:kolo_app/kolo_app.dart` also exports `kolo_ui`.

Outside the widget tree, such as in a background callback, `koloLanguageCode(prefs)` gives the app's language.

To work on Core and an app together, add `pubspec_overrides.yaml` to the app (do not commit it):

```yaml
dependency_overrides:
  kolo_app:
    path: ../Core/packages/kolo_app
  kolo_ui:
    path: ../Core/packages/kolo_ui
```

## Develop

```sh
flutter pub get
flutter analyze
flutter test packages/kolo_ui/test packages/kolo_app/test
cd example
flutter run
flutter test test/preview_test.dart --update-goldens --run-skipped   # refresh docs/*.png
```

## License & Community Guidelines

- [GNU GPL v3 License](LICENSE) — project license.
- [Code of Conduct](CODE_OF_CONDUCT.md) — expected behavior for contributors.
- [Contributing Guide](CONTRIBUTING.md) — how to help the project.
- [Security Policy](SECURITY.md) — reporting security issues.
