# Noct

An unobtrusive bedside and workspace companion that displays essential, at-a-glance information—time, date, and (upcoming) local weather—from across a room or desk without requiring active interaction.

> **Status:** Early Beta (`1.0.0-beta`)

## Features (Current Beta)

- **Ambient NightStand Display**: Low-glare, OLED-friendly dark canvas with high-legibility **Fredoka** variable typography and tabular digits.
- **Composable Grid Surface**: Built on `flutter_layout_grid`, supporting proportional `fr` tracks, cell spanning, and separate landscape/portrait layouts (`Classic Bedside` and `Split Date` presets).
- **Atomic Widgets**: Independent clock & date widgets (`clockTime`, `clockPeriod`, `clockDate`, `clockMonth`, `clockDay`, `clockWeekday`, `clockYear`, `divider`) with per-widget grid span constraints.
- **Unobtrusive Settings (`/settings`)**: Long-press or double-tap anywhere on the display to toggle 24-hour time, lock orientation (`Auto` / `Portrait` / `Landscape`), or switch NightStand faces—persisted via `shared_preferences`.

## Architecture

Feature-first layout under `lib/`:

```text
lib/
├── main.dart
├── app/
│   ├── noct_app.dart             # CircuitProvider root & MaterialApp routing
│   └── routes.dart               # Named route constants
├── core/
│   ├── di/di.dart                # Circuitry wires
│   ├── storage/                  # KeyValueStore abstraction & SharedPrefsStore
│   └── theme/noct_theme.dart     # Colors, dark theme, Fredoka typography
└── features/
    ├── clock/                    # ClockController, ClockState, CompanionScreen, atomic widgets
    ├── display/                  # DisplayController, DisplaySurface, NightstandFace & grid models
    └── settings/                 # SettingsScreen
```

## Key Packages

- [`circuitry_flutter`](https://pub.dev/packages/circuitry_flutter) — DI container scoping and lifecycle management
- [`flutter_layout_grid`](https://pub.dev/packages/flutter_layout_grid) — Fractional grid/matrix layout for NightStand faces
- [`shared_preferences`](https://pub.dev/packages/shared_preferences) — Persistent settings and face storage
- [`analyzer_kit_annotation`](https://pub.dev/packages/analyzer_kit_annotation) — Value equality annotations

## Running

```bash
flutter pub get
flutter run
```
