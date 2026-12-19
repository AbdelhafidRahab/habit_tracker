# Habit Tracker

**Build lasting habits — completely offline, free, and open source.**

Habit Tracker is a cross-platform Flutter application for **mobile** (Android, iOS) and **desktop** (Linux, macOS, Windows). There are no accounts, no ads, no analytics, and no cloud lock-in — your habits, streaks, and history stay on your device.

---

## Key Capabilities

- **Today View** — Fast, one-tap daily check-ins separated into **To do** and **Completed** sections with live counts, streak badges, and a 30-day calendar mini heatmap.
- **Flexible Weekly Scheduling** — Create, edit, archive, restore, and delete habits with daily or custom day-of-week schedules, 18 habit colors, and instant search across all 2,231 Material icons.
- **Schedule-Aware Streaks & History** — Current and longest streak calculations that respect rest days and Daylight Saving Time transitions, paired with a scrollable habit heatmap (`6 months`, `Full`, or `Custom` range).
- **Local Reminders** — Per-habit weekday-scheduled notifications (24-hour `HH:mm` clock) without external push servers.
- **Appearance & Calendar Preferences** — System, Light, and Obsidian Dark themes with Royal Violet branding, configurable first day of the week (`Sat`, `Sun`, or `Mon`), and customizable weekend days that update `Weekdays` / `Weekends` presets app-wide.
- **Portable JSON Backup** — Export (save to device or share) and import all habits, completions, and settings offline with validated **Merge** or **Replace** modes.
- **Accessible & Keyboard-Friendly** — Screen-reader semantics, 48×48dp touch targets, reduced-motion support, adaptive navigation rail on desktop, and keyboard shortcuts.

---

## Supported Platforms & Downloads

Pre-built release packages (with `SHA256SUMS.txt` checksums) are published automatically on **GitHub Releases** whenever a version tag (`v*.*.*`) is pushed:

| Platform | Release Artifact |
| --- | --- |
| **Android** | `habit-tracker-vX.Y.Z-android.apk` |
| **Linux (x64)** | `habit-tracker-vX.Y.Z-linux-x64.tar.gz` |
| **Windows (x64)** | `habit-tracker-vX.Y.Z-windows-x64.zip` |
| **macOS** | `habit-tracker-vX.Y.Z-macos.zip` |
| **iOS** | Build from source via Xcode (`flutter build ios`) |

> **Why is there no pre-built iOS download?**  
> Unlike Android, Linux, Windows, and macOS, iOS refuses to install unsigned apps directly. Automated unsigned builds (`--no-codesign`) require users to sideload and re-sign them (which expires every 7 days on a free Apple ID), while distributing a signed `.ipa` or TestFlight/App Store build requires a paid Apple Developer Program account ($99/year). iOS users can build and sign the app locally from source using Xcode.

---

## Keyboard Shortcuts (Desktop & External Keyboards)

| Shortcut | Action |
| --- | --- |
| `Ctrl + N` / `Cmd + N` | Create a new habit |
| `Alt + 1` or `Ctrl/Cmd + 1` | Switch to **Today** |
| `Alt + 2` or `Ctrl/Cmd + 2` | Switch to **Habits** |
| `Alt + 3` or `Ctrl/Cmd + 3` | Switch to **Settings** |

---

## Privacy & Offline Guarantee

- **Zero runtime network traffic:** `GoogleFonts.config.allowRuntimeFetching` is disabled at startup so typography never makes outbound HTTP requests.
- **On-device SQLite only:** All data lives locally in `habit_tracker.db` via Drift; no accounts, analytics SDKs, or crash trackers are bundled.
- **User-owned portability:** Full history can be exported to human-readable JSON at any time from **Settings → Export backup (JSON)**.

---

## Architecture & Technical Choices

The codebase uses a **feature-first layered architecture** with strict separation of concerns:

```text
Flutter UI (features/*/ui, core/widgets)
        │
        ▼  Bloc / Cubit
State & Domain Logic (features/*/logic/cubit)
        │
        ▼  Repositories & Services
Data Layer (Drift / SQLite, Local Notifications, JSON Backup)
```

UI widgets never access SQLite or platform plugins directly; repositories and services own all I/O while cubits own presentation state.

### Why These Libraries?

| Choice | Rationale |
| --- | --- |
| **Drift (SQLite)** | Type-safe Dart queries, reactive `Stream`s, explicit schema migrations, and fast date-range aggregations across all 5 platforms. |
| **flutter_bloc** | Predictable, testable state management with Cubits scoped per screen or app shell. |
| **get_it** | Lightweight service locator for wiring database instances, repositories, schedulers, and routing at startup. |
| **go_router** | Declarative typed routes (`AppRoutes`) with `StatefulShellRoute.indexedStack` for adaptive mobile/desktop navigation. |
| **freezed** | Immutable state and result unions with exhaustive pattern matching. |
| **flutter_local_notifications** | On-device per-habit weekday-scheduled reminders without remote push infrastructure. |
| **file_selector / share_plus** | Native OS file dialogs and share sheets for portable JSON backup export and import. |
| **Dio (optional)** | Isolated in `core/networking/` for optional future self-hosted sync; not registered in DI for offline operation. |

---

## Project Structure

```text
habit_tracker/
├── assets/
│   ├── google_fonts/             # Bundled Plus Jakarta Sans TTFs & OFL license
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
│   │   ├── home/                 # Adaptive 3-tab shell & keyboard shortcuts
│   │   ├── today/                # Daily check-in screen, To do/Completed & mini day grid
│   │   ├── habits/               # Habit CRUD, schedules, detail & activity heatmap
│   │   └── settings/             # Theme, calendar preferences & JSON backup
│   ├── main.dart                 # App entry point, offline font lock & DI init
│   └── my_app.dart               # Root MaterialApp.router widget
├── tool/
│   ├── generate_icon_catalog.dart # Regenerates the Material icon catalog
│   └── vendor_fonts.dart          # Downloads static Plus Jakarta Sans TTFs
└── test/                         # Unit, migration, cubit, a11y & widget tests
```

---

## Design System

- **Palette:** **Royal Violet & Ink** — rich violet primary (`#7C3AED`), calm light surfaces, and a crisp obsidian dark mode (`#0B0B10` canvas, `#14141D` cards), with warm coral/amber accents for active streaks.
- **Typography:** Plus Jakarta Sans (SIL Open Font License 1.1).

---

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart `^3.12.2`)
- Platform toolchain for your target (Android SDK + `adb`, Xcode, or Linux/macOS/Windows desktop build tools)

> **Note for Ubuntu / Snap Flutter installations:** If bare `flutter` resolves unexpectedly on your machine, prefix commands with `snap run flutter`.

### Setup & Run Locally

```bash
cd habit_tracker
flutter pub get

# Generate Drift & Freezed code
dart run build_runner build --delete-conflicting-outputs

# Vendor Plus Jakarta Sans TTFs
dart run tool/vendor_fonts.dart

# Check connected devices and run
flutter devices
flutter run -d <device_id>
```

> **Release build note:** Because all 2,231 Material icons are searchable dynamically by name at runtime, pass `--no-tree-shake-icons` when building release binaries (for example `flutter build apk --release --no-tree-shake-icons`).

### Quality Checks

```bash
flutter analyze
flutter test
```

---

## Contributing & Changelog

- See [CONTRIBUTING.md](./CONTRIBUTING.md) for architecture guidelines and development workflow.
- See [CHANGELOG.md](./CHANGELOG.md) for release history.

---

## License

Released under the [MIT License](./LICENSE). Bundled Plus Jakarta Sans typography is licensed under the [SIL Open Font License 1.1](./assets/google_fonts/OFL.txt).
