# Kolo Core — план винесення спільного

Статус: ключові рішення прийняті (розділ «Рішення»), кроки 0–4 зроблені (0 чекає перевірки на телефоні).

## Правило

У Core потрапляє те, що:

1. є принаймні у двох застосунках (Daili рахується як майбутній споживач),
2. не знає про предметну область (донації, записи, поїздки),
3. має маленький інтерфейс і ховає за ним помітну роботу.

Те, що є в одному застосунку, лишається в ньому, доки не з'явиться другий.

## Що є зараз

| Концепція | Bloody | Journi | Pedali |
| --- | --- | --- | --- |
| Riverpod | 2.6 | 2.6 | 3.4 |
| Сховище | sqflite | sqflite | drift |
| Тема: system/light/dark | так | так | так |
| Мова: en/uk/es/fr | так | так | так |
| Екран налаштувань | dropdown | картки (найзріліший) | dropdown |
| AppHeader | так | так | так |
| Splash | так | ні | так (копія Bloody) |
| Empty / error / loading | різнобій | `LoadError`, skeleton | `EmptyState`, `AsyncValueView` |
| Діалог підтвердження | inline | — | `showConfirmDialog` |
| Нагадування | так | так | ні |
| Бекап / імпорт | JSON | JSON з `format`+`version` | ні |
| Шеринг картинки | так | ні | так |
| Досягнення | так | ні | так |
| PIN-замок | ні | так | ні |
| Home widget | так | ні | ні |
| CI release | так | так | так |

## Структура репозиторію

Один репозиторій `kolo-core`, pub workspace, кілька пакетів. Межа між пакетами проходить
по нативних плагінах: застосунок не має отримувати дозволи й нативний код, яких не використовує.

```
kolo-core/
  packages/
    kolo_ui/             flutter
    kolo_app/            kolo_ui, riverpod, shared_preferences, flutter_localizations
    kolo_notifications/  flutter_local_notifications, timezone, flutter_timezone
    kolo_share/          share_plus, path_provider, file_picker
  example/               галерея: усі віджети, 4 seed-кольори, світла/темна
  .github/workflows/     тести Core + reusable workflow релізу застосунків
```

Підключення в застосунку:

```yaml
dependencies:
  kolo_app:
    git:
      url: https://github.com/NikitaBerezhnyj/kolo-core.git
      path: packages/kolo_app
      ref: v0.1.0
```

Для локальної розробки — `pubspec_overrides.yaml` з `path: ../../Core/packages/...` (у `.gitignore`).
`ref` завжди тег: зміна в Core не ламає застосунок, доки ти сам не піднімеш версію.
Один спільний тег на весь репозиторій.

## kolo_ui і kolo_app

Реалізовані; вигляд і перелік компонентів — [DESIGN.md](DESIGN.md).

- Спільні рядки (`KoloLocalizations`) живуть у `kolo_ui`, щоб віджети самі мали свої «Скасувати» і «Спробувати ще».
- Тема зберігається як `ThemeMode.name`. Старі формати не читаються: користувачів немає.
- Реакції на зміну мови (перепланувати сповіщення, оновити віджет) лишаються в застосунку: `ref.listen(localeProvider, ...)`.
- Анімований splash не переноситься.
- Вибір мови: системна визначається при першому запуску й зберігається. Daili отримує es і fr.

## kolo_notifications

Спільне в Bloody і Journi майже дослівно: ініціалізація timezone (включно з `Europe/Kiev`),
ініціалізація плагіна, дозволи, `scheduleIfFuture`, cancel.

Інтерфейс: `init(onTap)`, `permissionGranted()`, `requestPermission()`,
`scheduleAt(id, title, body, when, channel, exact)`, `cancelAll()`.

У застосунку лишається: що, коли і з яким текстом (`donation cooldown`, `streak`).
Тексти `NotificationStrings` в обох застосунках можна замінити на ARB через
`lookupAppLocalizations(locale)` — це зміна застосунків, не Core.

## kolo_share

- `captureAndShare(boundaryKey)` і `ShareCardScreen(card)` — з Pedali (краща реалізація, ніж offstage overlay у Bloody).
- `shareFile(name, bytes, mimeType)`, `pickFile()`.
- Конверт бекапу `{format, version, data}` з перевіркою, за зразком `backup_format.dart` Journi.
  Серіалізація таблиць і злиття даних лишаються в застосунку. Старі бекапи Bloody
  (без `format`) і Journi (без `data`) мають і далі імпортуватись.

## Не виносимо

| Що | Чому |
| --- | --- |
| База даних, репозиторії | sqflite проти drift, схеми доменні. Спільного інтерфейсу тут немає |
| PIN-замок (Journi) | один споживач. Кандидат №1, щойно замок знадобиться ще десь |
| Досягнення | різні моделі (Bloody рахує в сервісі, Pedali — metric/target). Спільний тільки вигляд, повернутися після уніфікації UI |
| Home widget (Bloody) | один споживач; Daili 1.1 буде другим |
| Firebase analytics/crashlytics | лише Journi |
| Карта, GPS, одиниці виміру | Pedali |
| Графіки й статистика | різні дані й вигляд |
| Утиліти дат | кілька рядків поверх `intl`, у кожного свої |

## Порядок робіт

Кожен крок закінчується застосунком, що збирається і працює.

0. **Вирівняти застосунки.** _Зроблено; чекає перевірки на телефоні._ Bloody і Journi на Riverpod 3; однакові версії `share_plus`,
   `file_picker`, `permission_handler`, `intl`, `flutter_lints`; один Flutter SDK у CI.
1. **`kolo-core`**: `kolo_ui`, `kolo_app`, галерея, тести, CI. _Зроблено, `v0.1.0` опублікований._
2. **Pedali — перший споживач**: тема, шапка, стани, діалог, налаштування з Core; прибрати splash. _Зроблено в гілці `feat/kolo-core`, перевірено на емуляторі; GPS чекає перевірки на телефоні. Реліз на GitHub для Core не потрібен: застосунки тягнуть git-тег._
3. **Journi**: тема, налаштування, шапка, стани, головна дія з Core. _Зроблено в гілці `feat/kolo-core`, перевірено на емуляторі._
4. **Bloody** (з прибиранням splash). Змінюється найбільше візуально. _Зроблено в гілці `feat/kolo-core`: структура `core/` + `features/`, тести, тема, налаштування, шапка й дії з Core; перевірено на емуляторі, бекап-файли й поширення чекають перевірки на телефоні._
5. **`kolo_notifications`** (Journi + Bloody), **`kolo_share`** (Bloody + Pedali + Journi).
6. **Daili** будується вже на Core. Його `DESIGN.md` — добра основа для спільного дизайн-документа.
7. **CI**: один reusable workflow релізу замість трьох копій.

## Дизайн-система

[DESIGN.md](DESIGN.md) тут — спільний. `DESIGN.md` кожного застосунку описує лише відмінності: акцент і власні компоненти.

## Рішення

- `kolo-core` публічний, GPL v3. Усе в екосистемі поки open source.
- Bloody і Journi переходять на Riverpod 3 окремими комітами до міграції на Core.
- Чотири пакети, один спільний тег версії.
- Спільний вигляд — за Journi/Daili: плоскі тональні картки без тіней; акцент і фірмові
  елементи в кожного свої.
- Анімований splash прибираємо.
- Один формат збереженої теми, без міграцій.
- Нейтральні поверхні спільні для всіх застосунків; від seed залежить лише акцент.
- Вибір мови без змін, без «Як у системі».
- Спільні рядки чотирма мовами: en, uk, es, fr.
