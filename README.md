# Habit Tracker

**Build lasting habits — completely offline, free, and open source.**

Habit Tracker is a cross-platform Flutter application for **mobile** (Android, iOS) and **desktop** (Linux, macOS, Windows). There are no accounts, no ads, and no cloud lock-in — your habits, streaks, and history stay on your device.

---

## Key Capabilities

- **Today View** — Fast, one-tap daily check-ins for habits scheduled today.
- **Flexible Scheduling** — Create, edit, and archive habits with daily or custom weekly day-of-week schedules.
- **Streaks & History** — Current and longest streak tracking alongside a 12-week calendar heatmap.
- **Insights** — Completion rates over 7, 30, and 90 days.
- **Local Reminders** — Global daily check-in reminders and per-habit scheduled weekday notifications without external push servers.
- **Appearance & Calendar Preferences** — Light, dark, and system themes, customizable brand accent colors, and configurable first day of the week (Monday, Sunday, or Saturday).
- **Portable JSON Backup** — Export and import all habits, streaks, and settings offline with merge or full-restore modes.
- **100% Offline** — All core features work in airplane mode by design.

---

## Supported Platforms

| Platform | Target |
| --- | --- |
| **Mobile** | Android, iOS |
| **Desktop** | Linux, macOS, Windows |

---

## Architecture & Technical Choices

The codebase uses a **feature-first layered architecture** with strict separation of concerns:

```
Flutter UI (features/*/ui, core/widgets)
        │
        ▼  Bloc / Cubit
State & Domain Logic (features/*/logic/cubit)
        │
        ▼  Repositories
Data Layer (Drift / SQLite)
```

UI widgets never access SQLite or network clients directly; repositories own all I/O and cubits own presentation state.

### Why These Libraries?

| Choice | Rationale |
| --- | --- |
| **Drift (SQLite)** | Type-safe Dart queries, reactive `Stream`s, explicit schema migrations, and fast indexed date-range aggregations for streaks and heatmaps across all 5 platforms. |
| **flutter_bloc** | Predictable, testable state management with Cubits scoped per feature. |
| **get_it** | Lightweight service locator for wiring repositories, database instances, and routing at startup. |
| **go_router** | Declarative, typed route definitions via `AppRoutes`. |
| **freezed** | Immutable state and result unions with exhaustive pattern matching. |
| **flutter_local_notifications** | On-device daily and weekday-scheduled reminders across mobile and desktop without remote push infrastructure. |
| **file_selector / share_plus** | Native OS file dialogs and share sheets for portable JSON backup export and import. |
| **Dio (optional)** | Isolated in `core/networking/` for optional future sync; not registered in DI for offline operation. |

---

## Project Structure

```text
habit_tracker/
├── assets/
│   ├── images/
│   └── svgs/
├── lib/
│   ├── core/
│   │   ├── database/             # Drift database, schema migrations & tables
│   │   ├── di/                   # get_it service locator setup
│   │   ├── global_fuctionality/  # App-wide preferences model, repo & cubit
│   │   ├── helpers/              # App constants, regex, extensions
│   │   ├── icons/                # Full Material icon catalog & search
│   │   ├── networking/           # Isolated HTTP client & error handling
│   │   ├── reminders/            # Local notification scheduling & timezone sync
│   │   ├── routing/              # go_router configuration & route constants
│   │   ├── theming/              # Light/dark themes, accents, spacing & radii
│   │   └── widgets/              # Reusable UI components
│   ├── features/
│   │   ├── splash/               # Animated launch screen
│   │   ├── home/                 # Adaptive 4-tab navigation shell (bar / rail)
│   │   ├── today/                # Daily check-in screen & live streak badges
│   │   ├── habits/               # Habit CRUD, schedules, detail & 12-week heatmap
│   │   ├── insights/             # 7/30/90-day completion rates & activity heatmap
│   │   └── settings/             # Theme, week start, reminders & JSON backup
│   ├── main.dart                 # App entry point & DI initialization
│   └── my_app.dart               # Root MaterialApp.router widget
├── tool/
│   └── generate_icon_catalog.dart # Regenerates the Material icon catalog
└── test/                         # Unit and widget tests
```

---

## Design System

- **Palette:** **Emerald & Ink** — growth-green primary (`#1B7A4E`), calm mint surfaces, and coral accents for streak highlights.
- **Typography:** Plus Jakarta Sans.

---

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart `^3.12.2`)
- Platform tooling for your target (e.g., Android SDK + `adb` for Android, or Linux/macOS/Windows desktop toolchain)

> **Note for Ubuntu/Snap Flutter installations:** If `flutter` resolves incorrectly on your system, prefix commands with `snap run flutter`.

### Run Locally

```bash
cd habit_tracker
flutter pub get

# Generate freezed / json_serializable / drift code
dart run build_runner build --delete-conflicting-outputs

# Run on a connected device or desktop
flutter devices
flutter run -d <device_id>  
```

### Quality Checks

```bash
flutter analyze
flutter test
```

---

## License

Released under the **MIT License**.
