# Kolo Core

Shared Flutter packages of the Kolo apps (Bloody, Journi, Pedali, Daili).

| Package             | Holds                                          |
| ------------------- | ---------------------------------------------- |
| `packages/kolo_ui`  | theme, tokens, base widgets, shared strings    |
| `packages/kolo_app` | startup, theme mode, language, settings screen |
| `packages/kolo_notifications` | scheduled local notifications |
| `packages/kolo_share` | sharing files and card images |
| `packages/kolo_backup` | backup files |

The look and the rules for building on it are in [DESIGN.md](DESIGN.md).

## Use in an app

```yaml
dependencies:
  kolo_app:
    git:
      url: https://github.com/NikitaBerezhnyj/kolo-core.git
      path: packages/kolo_app
      ref: v0.3.8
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

`package:kolo_app/kolo_app.dart` also exports `kolo_ui`, and `kolo_backup` exports `kolo_share`. List only the top Kolo package an app uses: pub treats a package that also arrives through another one as a second source and fails to resolve.

Outside the widget tree, such as in a background callback, `koloLanguageCode(prefs)` gives the app's language.

To work on Core and an app together, add `pubspec_overrides.yaml` to the app (do not commit it):

```yaml
dependency_overrides:
  kolo_app:
    path: ../Core/packages/kolo_app
  kolo_ui:
    path: ../Core/packages/kolo_ui
```

## Notifications

Add `kolo_notifications` the same way as `kolo_app`, with `path: packages/kolo_notifications` and the same `ref`.

The package cannot provide these, so the app does:

- `POST_NOTIFICATIONS` and `RECEIVE_BOOT_COMPLETED` in the Android manifest;
- the `ScheduledNotificationReceiver` and `ScheduledNotificationBootReceiver` receivers of `flutter_local_notifications`;
- core library desugaring in the Gradle build;
- `@drawable/ic_notification`;
- R8 rules in `android/app/proguard-rules.pro`, or a release build crashes with "Missing type parameter" when it reads what is scheduled:

  ```
  -keepattributes Signature
  -keep,allowobfuscation,allowshrinking class com.google.gson.reflect.TypeToken
  -keep,allowobfuscation,allowshrinking class * extends com.google.gson.reflect.TypeToken
  -keep class com.dexterous.** { *; }
  ```

`schedule` is inexact by default. With `exact: true` the manifest also declares `USE_EXACT_ALARM` and `SCHEDULE_EXACT_ALARM` (the latter with `android:maxSdkVersion="32"`). Google Play allows `USE_EXACT_ALARM` only to calendar and alarm apps. Without the permission the delivery is inexact again.

## Sharing and backups

Add `kolo_share`, or `kolo_backup` if the app also has backups, the same way as `kolo_app`, with the matching `path` and the same `ref`.

- `koloShareFile` and `KoloShareCardScreen` come from `kolo_share`.
- `KoloBackup` from `kolo_backup` writes, shares and picks the backup file. The app decides what goes into it and whether restoring replaces or merges.

## App layout

Every Kolo app is laid out the same way. Create a folder when it gets its first file.

```
lib/
  main.dart          startup only
  app/               the app widget (`seed`, `icon`), theme extensions, startup routing
  core/              what several features use and no feature owns, by topic:
                     constants/, db/, providers/, utils/, widgets/, ...
  features/<name>/
    data/            I/O: repositories and platform adapters
    domain/          models and rules
    providers/       Riverpod providers and notifiers
    screens/         whole screens
    widgets/         parts of screens
  l10n/
test/
  features/<name>/   mirrors lib/
  helpers/           shared fakes and fixtures
```

- A repository gets the database from a provider.
- The start screen belongs to the feature it shows (Pedali: `features/rides`). `features/home` is for a start screen that combines several features.
- Helpers that turn dates, times and durations into text live in `core/utils/format.dart`.
- Nothing imports `main.dart`.

## Develop

```sh
flutter pub get
flutter analyze
flutter test packages/kolo_ui/test packages/kolo_app/test packages/kolo_notifications/test packages/kolo_share/test packages/kolo_backup/test
cd example
flutter run
flutter test test/preview_test.dart --update-goldens --run-skipped   # refresh docs/*.png
```

## License & Community Guidelines

- [GNU GPL v3 License](LICENSE) — project license.
- [Code of Conduct](CODE_OF_CONDUCT.md) — expected behavior for contributors.
- [Contributing Guide](CONTRIBUTING.md) — how to help the project.
- [Security Policy](SECURITY.md) — reporting security issues.
