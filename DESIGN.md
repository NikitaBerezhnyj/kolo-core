---
name: Kolo
description: One calm system for the Kolo apps; each brings a single accent.
colors:
  seed-bloody: "#E53935"
  seed-journi: "#5C6BC0"
  seed-pedali: "#EF6C00"
  seed-daili: "#006A63"
  ground: "#F3F3F5"
  ground-dark: "#121316"
  card: "#FFFFFF"
  card-dark: "#222328"
  well: "#E5E5E9"
  well-dark: "#2E2F35"
  ink: "#1B1B1F"
  ink-dark: "#E4E4E8"
  ink-muted: "#48484F"
  ink-muted-dark: "#C4C4CC"
  outline: "#75757D"
  outline-dark: "#8E8E96"
  hairline: "#D4D4DA"
  hairline-dark: "#3F4047"
  success: "#2E7D32"
  success-dark: "#81C784"
  warning: "#8A5100"
  warning-dark: "#FFB74D"
rounded:
  mark: "8dp"
  inner: "16dp"
  container: "24dp"
  round: "9999dp"
spacing:
  xs: "4dp"
  sm: "8dp"
  md: "16dp"
  lg: "24dp"
  xl: "32dp"
components:
  card:
    backgroundColor: "{colors.card}"
    textColor: "{colors.ink}"
    rounded: "{rounded.container}"
  field:
    backgroundColor: "{colors.well}"
    rounded: "{rounded.inner}"
  button:
    rounded: "{rounded.round}"
    height: "48dp"
  bottom-action:
    rounded: "{rounded.round}"
    height: "56dp"
  mark:
    rounded: "{rounded.round}"
    size: "88dp"
---

# Design System: Kolo

## Overview

**Creative North Star: "The Circle"**

Kolo is Ukrainian for a circle, a wheel, a round. Every app in the family is about something that comes round: the wait until the next donation, the day-by-day streak, the turning wheel, the dates that return each year. The system says so with one shape rule: **what you press or count is round; what holds content has soft corners.**

Everything else stays quiet. The apps are Material 3 on the system font, flat and tonal, on the same neutral surfaces in light and dark. An app is told apart by its accent, its mark and its own domain components, never by a different card, button or header.

`koloTheme(seed:, brightness:)` in `kolo_ui` is the single source of these values; this file explains them.

**Key Characteristics:**
- One neutral ground and card for every app; one accent per app.
- Round buttons, chips, switches and marks; 24dp cards, sheets and dialogs.
- Flat: depth is tone, never shadow.
- One big heavy tabular number where an app has one to show.

## Colors

Neutral surfaces carry the family; the seed carries the app.

### Accent
`primary`, `primaryContainer` and `secondaryContainer` are generated from the app's seed. `primary` keeps the seed's saturation (Material's fidelity variant) at a tone that holds 4.5:1; containers are the calmer default variant.

**Warm seeds** (orange, amber: hue 15 to 60) turn brown at that tone, so `primary` is the seed itself with a white label (3:1, accepted to match the app icon). Accent-colored text reads `context.koloColors.accent`, which is darker in the light theme; for every other seed it equals `primary`.

Seeds: Bloody {colors.seed-bloody}, Journi {colors.seed-journi}, Pedali {colors.seed-pedali}, Daili {colors.seed-daili}.

### Neutral
- **Ground**: scaffold and app bar.
- **Card**: cards, dialogs.
- **Well**: input fields and other recesses.
- **Ink** and **Muted Ink**: primary and secondary text.
- **Outline**, **Hairline**: control edges, dividers.

### Status
`context.koloColors.success` and `.warning`, plus Material `error`. Never the only signal: pair with an icon or words.

### Named Rules
**The One Seed Rule.** An app chooses a seed and nothing else. No hex literals in widgets; read `colorScheme` and `koloColors`.

**The Domain Color Rule.** A color that means something in one app only (ice for a freeze, the ends of a route) lives in that app's `ThemeExtension`, passed through `KoloApp.themeExtensions`, with a light and a dark value.

## Typography

**Font:** the system face (Roboto), Material 3 type scale, no custom sizes.

- **Display** (800, tabular, tight): the one number a screen is about.
- **Headline, Title** (600): screen titles, state titles, card titles.
- **Body, Label** (Material defaults): everything else; secondary text in Muted Ink.

### Named Rules
**The One Number Rule.** At most one display-sized number per screen.

**The Tabular Rule.** Times, counts and values that change use `koloTabularFigures`.

## Layout

Single column, portrait. Screens pad 16dp; groups are 16dp apart, sections inside a card are parted by hairlines inset 16dp. Spacing is `KoloSpace` (4, 8, 16, 24, 32). On wide screens content stays within 600dp (`koloSidePadding` for the side padding of screen content). A navigation rail replaces the bottom bar from `koloMediumWidth` (600dp); a screen may split into two panes from `koloExpandedWidth` (840dp). Phones are portrait only. Touch targets are at least 48dp. Layouts hold at 2x text size: text wraps, single words shrink, nothing is clipped.

## Elevation & Depth

Flat. Cards, app bar, floating action button and navigation bar have no shadow and no scroll tint. A thing stands out by sitting on a different tone.

## Shapes

| Radius | For |
| --- | --- |
| round | buttons, chips, switches, FAB, marks, day discs, badges |
| 24dp `KoloRadius.container` | cards, bottom sheets, dialogs |
| 16dp `KoloRadius.inner` | fields, tiles and snackbars: things inside or over a container |
| 8dp `KoloRadius.mark` | highlights and placeholders |

No borders on containers.

## Components

Material widgets are already themed. Use them directly; do not wrap them.

| Need | Use |
| --- | --- |
| Home with tabs | `KoloTabShell`: bar, or rail on wide screens; back goes to the first tab |
| Screen header | `KoloAppBar` (home passes the app's `mark`; `content` holds a search field) |
| The screen's main action | `KoloBottomAction` in `bottomNavigationBar` |
| Other actions | `FilledButton.tonal`, `OutlinedButton`, `TextButton`. No `ElevatedButton` |
| Grouped rows | `KoloSection` with `ListTile`, `SwitchListTile` |
| Free-form block | `Card` |
| Icon badge, done day | `KoloMark` (`filled` when earned or done) |
| Achievements | `KoloAchievementSection`, `KoloAchievementUnlockScreen`; levels of one icon differ by `badge` |
| Pager position | `KoloPageDots` |
| An optional suggestion on home | `KoloOfferCard`: one at a time, the decline is remembered |
| Nothing to show / failed | `KoloEmptyState`, `KoloErrorState` |
| Loading | `KoloAsyncView` with its `KoloListSkeleton`. A screen never shows a value before it has loaded. A custom `KoloSkeleton` only where a wrong placeholder would mislead or the layout would jump: one block per region, not a copy of the layout |
| An `AsyncValue` | `KoloAsyncView` |
| Confirming something | `showKoloConfirm` |
| Settings | `KoloSettingsScreen(sections: [...])`: theme and language first, then the app's own sections |
| Sharing a card as an image | `KoloShareCardScreen` from `kolo_share` |
| Brief feedback | `SnackBar` |
| Icons | `Icons.*_rounded` only |

`example/` shows all of them in every accent; `docs/*.png` are its screenshots.

### An app's own component

1. First try to compose the components above.
2. It lives in the app. It moves here when a second app needs it.
3. Colors from `colorScheme`, `koloColors` or the app's extension; spacing from `KoloSpace`; corners from the Shapes table.
4. If it is pressed or counted, it is round.
5. Flat, system font, rounded Material icons.
6. 48dp targets, a semantics label, light and dark, 2x text, instant when `MediaQuery.disableAnimationsOf` is true (`koloDuration`).

## Do's and Don'ts

### Do:
- **Do** keep one filled primary action per screen.
- **Do** write button labels that name the action.
- **Do** give every icon-only button a tooltip.

### Don't:
- **Don't** add shadows, gradients or borders to containers.
- **Don't** restyle a card, button, field or header inside an app. If the system is wrong, change it here.
- **Don't** tint surfaces with the accent.
- **Don't** add an icon package or a font.
