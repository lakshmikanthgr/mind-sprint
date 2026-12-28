# MindSprint Kids

**MindSprint** is an offline-first, Elevate-inspired daily brain-training Flutter app built for kids aged **3–12**. It combines bite-sized daily workouts, adaptive multi-age difficulty, 12 guided **English Lessons**, an SQLite question bank with anti-repeat tracking, a friendly animated mascot (**Sparky**), streaks, badges, sibling profiles, and a math-gated Parent Summary.

---

## Key Features

- **Adaptive Multi-Age Difficulty (Ages 3–12)**: Automatically tunes challenges across four tracks (**Little Sprout 3–4**, **Explorer 5–6**, **Adventurer 7–9**, **Champion 10–12**) plus dynamic per-skill mastery levels (1–10).
- **12 Structured English Lessons (SQLite-Backed)**: Guided Sparky teaching cards + practice quizzes covering ABC phonics, animal sounds, colors, word families, sight words & opposites, simple sentences (`a/an/is/are`), grammar, homophones, mini reading stories, Greek/Latin roots, figurative language, and reading inference.
- **4 Brain-Training Mini-Games**:
  - **Rocket Math** (Math & Numbers — emoji counting from age 3 up to algebra sparks at age 12)
  - **Word Spark** (Reading, Vocabulary & Word Builder letter tiles)
  - **Memory Matrix** (Visual Memory & Focus — 2×2 grids for toddlers up to 5×5 grids for champions)
  - **Pattern Lab** (Logic, Sequences, Odd-One-Out & Analogies)
- **SQLite Content Bank + Anti-Repeat Tracking**: 188 curated questions & 12 lessons seeded from JSON into on-device SQLite (`mindsprint_content.db`), prioritizing unseen questions per child before cycling.
- **Daily Sprint & Motivation**: 3 curated games each day, +100 bonus XP upon daily completion, MindSprint Score (100–1000), 7-day activity streak strip, and 9 unlockable trophies/badges.
- **Offline Multi-Kid Profiles & Parent Summary**: Sibling profiles saved on-device plus a math-gated Parent Hub showing accuracy, English lesson progress, and adaptive age controls.

---

## Download Android APK

Ready-to-install universal Android APKs are included in this repository:
- [`releases/mindsprint-v1.1.0.apk`](releases/mindsprint-v1.1.0.apk) (Latest — Ages 3–12, SQLite bank, 12 English Lessons)
- [`releases/mindsprint-v1.0.0.apk`](releases/mindsprint-v1.0.0.apk) (Initial release)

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
