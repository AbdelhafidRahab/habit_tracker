# Contributing to Habit Tracker

Thank you for your interest in contributing to **Habit Tracker**! This guide covers our architecture boundaries, local development workflow, and pull request conventions.

---

## Core Principles

1. **Offline-first & privacy-preserving:** All core functionality works 100% offline with zero accounts, ads, or background telemetry. Typography is loaded offline (`GoogleFonts.config.allowRuntimeFetching = false`).
2. **Strict layer boundaries:**
   - **UI (`lib/features/*/ui/`, `lib/core/widgets/`):** Pure presentation. Widgets never access SQLite (`AppDatabase`) or HTTP clients directly.
   - **State & Logic (`lib/features/*/logic/cubit/`):** Scoped `Cubit`s with immutable `freezed` states.
   - **Data (`lib/features/*/data/`, `lib/core/database/`):** Repositories own all Drift/SQLite queries, transactions, and side-effect coordination (such as local reminder scheduling).
3. **Theme & Accessibility:**
   - Read colors from `Theme.of(context).colorScheme` and tokens from `AppSpacing` / `AppRadii` so every screen adapts cleanly across Light and Dark modes and custom brand accents.
   - Every interactive control must expose a clear `Semantics` label / tooltip and at least a `48×48` logical-pixel touch target where layout permits.
   - Respect reduced-motion preferences via `MediaQuery.disableAnimationsOf(context)`.

---

## Local Setup

```bash
git clone https://github.com/abdelhafidrahab/habit_tracker.git
cd habit_tracker
flutter pub get

# Generate Drift and Freezed sources
dart run build_runner build --delete-conflicting-outputs

# (Optional) Vendor Plus Jakarta Sans TTF weights into assets/google_fonts/
dart run tool/vendor_fonts.dart
```

> **Ubuntu / Snap Flutter tip:** If `dart` is bundled inside your `flutter` snap, run `flutter pub run build_runner build` or `snap run flutter ...`.

### Regenerating the Material Icon Catalog

After upgrading the Flutter SDK, regenerate `lib/core/icons/material_icon_catalog.dart` so newly added Material icons become searchable:

```bash
dart run tool/generate_icon_catalog.dart
```

---

## Quality Checks

Every pull request must pass static analysis and the full test suite with zero warnings:

```bash
flutter analyze
flutter test
```

- **Database migrations:** Whenever changing a Drift table in `lib/core/database/tables/`, increment `AppDatabase.schemaVersion`, add an `onUpgrade` step, and add a migration test under `test/core/database/`.
- **Pure domain logic:** Schedule bitmasks (`Schedule`) and streak / heatmap math (`StreakCalculator`) must remain pure Dart with deterministic unit tests.

---

## Branching & Pull Requests

- Branch from `develop` using descriptive names (`feature/<short-name>`, `fix/<short-name>`, `docs/<short-name>`).
- Use [Conventional Commits](https://www.conventionalcommits.org/) (`feat(habits): ...`, `fix(reminders): ...`, `test(streaks): ...`, `docs: ...`).
- Target `develop` when opening pull requests; `main` is reserved for verified release merges.

---

## License

By contributing to Habit Tracker, you agree that your contributions will be licensed under the [MIT License](./LICENSE).
