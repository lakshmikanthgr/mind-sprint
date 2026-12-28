# MindSprint Kids

**MindSprint** is an offline-first, Elevate-inspired daily brain-training Flutter app built for kids aged **5–12**. It combines bite-sized daily workouts, adaptive multi-age difficulty, a friendly animated mascot (**Sparky**), streaks, badges, sibling profiles, and a math-gated Parent Summary.

---

## Key Features

- **Adaptive Multi-Age Difficulty (Ages 5–12)**: Automatically tunes challenges across three tracks (**Explorer 5–6**, **Adventurer 7–9**, **Champion 10–12**) plus dynamic per-skill mastery levels (1–10).
- **4 Brain-Training Mini-Games**:
  - **Rocket Math** (Math & Numbers)
  - **Word Spark** (Reading, Vocabulary & Word Builder)
  - **Memory Matrix** (Visual Memory & Focus)
  - **Pattern Lab** (Logic, Sequences & Reasoning)
- **Daily Sprint & Motivation**: 3 curated games each day, +100 bonus XP upon daily completion, MindSprint Score (100–1000), 7-day activity streak strip, and 8 unlockable trophies/badges.
- **Offline Multi-Kid Profiles**: Create and switch between sibling profiles stored privately on-device via `shared_preferences`.
- **Parent Summary Hub**: Kid-proof multiplication gate protecting accuracy snapshots, strongest/focus skill insights, recent session logs, adaptive age controls, and profile management.

---

## Download Android APK

A ready-to-install universal Android APK (v1.0.0) is included in this repository:
- [`releases/mindsprint-v1.0.0.apk`](releases/mindsprint-v1.0.0.apk) (~48 MB)

---

## Documentation

| Document | What It Covers |
| --- | --- |
| [Architecture Guide](docs/ARCHITECTURE.md) | App layers, directory structure, state & persistence flow, data schema, and UI design system |
| [Content & Curriculum Guide](docs/CONTENT_AND_CURRICULUM.md) | Game mechanics, age-band curriculum matrix, Daily Sprint algorithm, scoring/XP/badge formulas, and how to extend content |
| [Build & APK Guide](docs/BUILD_AND_APK_GUIDE.md) | Environment setup, running tests, generating release/split APKs & AABs, signing for Play Store, Wi-Fi ADB deployment, and iOS build notes |

---

## Quick Start

```bash
# 1. Install dependencies
flutter pub get

# 2. Run static analysis & unit/widget tests
flutter analyze
flutter test

# 3. Run on a connected device or emulator
flutter run

# 4. Build a release Android APK
flutter build apk --release
```

Output APK path: `build/app/outputs/flutter-apk/app-release.apk`
