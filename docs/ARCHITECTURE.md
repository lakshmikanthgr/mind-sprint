# MindSprint Architecture Guide

This document describes the technical architecture, module structure, state management, persistence layer, and UI system of **MindSprint**.

---

## 1. High-Level Overview

MindSprint is a cross-platform Flutter application (Dart `^3.14.4`, Flutter `3.50+`) designed to be **100% offline-first** with zero backend dependencies in v1. It follows a clean layered structure:

```mermaid
flowchart TD
    UI["Presentation Layer (lib/screens & lib/widgets)"]
    State["State Management (AppState - ChangeNotifier)"]
    Engines["Adaptive Game Engines (lib/games/game_engine.dart)"]
    ContentDB["Content Store (ContentDatabase -> SQLite + JSON Assets)"]
    Models["Domain Models (lib/models)"]
    Storage["Profile Persistence (StorageService -> SharedPreferences)"]

    UI -->|"Reads state & dispatches actions"| State
    UI -->|"Generates age-tuned sessions"| Engines
    Engines -->|"Queries unseen questions & lessons"| ContentDB
    State -->|"Seeds & caches lessons"| ContentDB
    State -->|"Updates profiles, XP, streaks, badges"| Models
    State -->|"Serializes JSON profiles"| Storage
```

### Core Architectural Principles
1. **Offline-First & Private by Design**: All kid profiles, scores, streaks, and session histories live strictly on-device in JSON-encoded `SharedPreferences`. No personal data leaves the device.
2. **Deterministic + Adaptive Gameplay**: Daily Sprint game selections are deterministic per `(date, profileId)` so kids see a consistent 3-game workout throughout the day, while question generators dynamically adapt to both the child's **AgeBand** and **per-skill mastery level**.
3. **Zero Heavy Third-Party Runtime Dependencies**: Uses Flutter's decoupled `material_ui`, custom `CustomPainter` graphics (Sparky mascot, score ring, confetti), and `shared_preferences` so builds stay lightweight and portable across Android, iOS, Web, and Desktop.

---

## 2. Project Directory Structure

```text
lib/
├── main.dart                         # App entry point, MindSprintApp root & loading/routing gate
├── theme/
│   └── app_theme.dart                # Color palette, skill pillar colors, Material 3 ThemeData
├── models/
│   ├── skill_type.dart               # SkillType enum (math, reading, memory, logic) & UI metadata
│   ├── english_lesson.dart           # EnglishLesson & LessonLearnCard models
│   └── kid_profile.dart              # AgeBand (3–12), KidAvatar, BadgeDefinition, GameSessionRecord, KidProfile
├── services/
│   ├── content_database.dart         # SQLite database (sqflite) seeded from JSON assets + anti-repeat tracking
│   ├── storage_service.dart          # SharedPreferences JSON load/save for kid profiles
│   └── app_state.dart                # ChangeNotifier managing profiles, lessons, Daily Sprint, XP, streaks & badges
assets/
└── data/
    ├── english_lessons.json          # 12 structured English Lessons (3 per age band, 36 learn cards, 78 questions)
    └── question_bank.json            # 110 Word Choice, Word Builder Scramble, and Logic questions (ages 3–12)
├── games/
│   └── game_engine.dart              # MathEngine, WordEngine, MemoryEngine, LogicEngine & question models
├── widgets/
│   ├── sparky_mascot.dart            # Animated CustomPainter mascot with 4 mood expressions
│   └── sprint_widgets.dart           # SprintButton (3D tactile), AvatarBadge, SprintScoreRing, ConfettiBurst, StatPill
└── screens/
    ├── onboarding_screen.dart        # First-run setup + modal Kid Profile creator/editor
    ├── home_shell.dart               # 4-tab NavigationBar shell + top profile switcher bottom sheet
    ├── today_tab.dart                # Elevate-style Daily Sprint dashboard & Brain Powers grid
    ├── games_tab.dart                # Filterable Brain Arcade for free-play sessions
    ├── progress_tab.dart             # MindSprint Score ring, 7-day streak calendar, skill bars, trophy case
    ├── parent_tab.dart               # Kid-proof multiplication gate + Parent Insights & profile management
    ├── game_play_screen.dart         # Unified playable runner for Choice, Word Scramble, and Memory Grid games
    └── game_result_screen.dart       # Post-game celebration, confetti, star rating, badges & Daily Sprint chaining
test/
└── widget_test.dart                  # Unit tests (all 4 engines + persistence) and end-to-end widget flow test
```

---

## 3. Navigation & Screen Flow

```mermaid
flowchart LR
    Boot["MindSprintApp (init AppState)"] -->|No profiles| Onboard["OnboardingScreen"]
    Boot -->|Profile exists| Shell["HomeShell (4 Bottom Tabs)"]
    Onboard -->|Profile created| Shell

    Shell --> Today["TodayTab (Daily Sprint)"]
    Shell --> Games["GamesTab (Brain Arcade)"]
    Shell --> Progress["ProgressTab (Stats & Badges)"]
    Shell --> ParentGate["ParentTab (Math Gate -> Dashboard)"]

    Today -->|"Launch Game"| Play["GamePlayScreen"]
    Games -->|"Launch Game"| Play
    Play -->|"Session Complete"| Result["GameResultScreen"]
    Result -->|"Next Sprint Game"| Play
    Result -->|"Done / Home"| Shell
    Shell -->|"Tap Avatar"| Switcher["Profile Switcher Sheet"]
    Switcher -->|"Add Kid"| Onboard
    ParentGate -->|"Add / Edit Kid"| Onboard
```

---

## 4. State Management & Lifecycle

State is managed centrally in `AppState` (`lib/services/app_state.dart`), which extends `ChangeNotifier` and is observed via `AnimatedBuilder` at the app root (`MindSprintApp`).

### Key Responsibilities of `AppState`
- **Initialization (`init`)**: Asynchronously hydrates profiles and the active profile ID from `StorageService`.
- **Profile CRUD**: `addProfile`, `switchProfile`, `updateProfile`, `deleteProfile`, and `resetProfileProgress`.
- **Daily Sprint Resolution**:
  - `dailySprintSkillsFor(profile, [date])`: Deterministically picks 3 of the 4 skills for the current calendar date.
  - `completedDailySkillsToday(profile)`, `nextDailySprintSkill(profile)`, and `isDailySprintComplete(profile)`.
- **Session Recording (`recordGameSession`)**:
  - Calculates accuracy, XP earned, MindSprint skill score delta, adaptive skill level adjustment, daily streak progression, personal bests, Daily Sprint completion bonus (+100 XP), and badge unlocks.
  - Prepends a `GameSessionRecord` (retaining the latest 50 sessions per kid) and persists immediately to disk.
  - Returns a `SessionOutcome` value object consumed by `GameResultScreen`.

---

## 5. Persistence & SQLite Schema

### 5.1 Content Database (`SQLite` — `mindsprint_content.db`)
Managed by `ContentDatabase` (`lib/services/content_database.dart`) using `sqflite` (with `sqflite_common_ffi` in unit tests and automatic in-memory JSON fallback on Flutter Web):

| Table | Purpose |
| --- | --- |
| `metadata` | Tracks `seed_version` so bundled JSON upgrades auto-reseed safely |
| `english_lessons` | Stores all 12 English Lessons (`age_band`, `order_index`, `learn_cards_json`, `question_count`) |
| `choice_questions` | Indexed store (`skill`, `age_band`, `lesson_id`) for Word Spark, Pattern Lab, and English Lesson questions |
| `word_scrambles` | Indexed store (`age_band`) for Word Builder letter-tile puzzles |
| `seen_questions` | Per-kid anti-repeat log `(profile_id, question_id, seen_at)` prioritizing unseen questions first |

### 5.2 Profile Persistence (`SharedPreferences`)

`StorageService` (`lib/services/storage_service.dart`) stores two keys:

| Key | Type | Contents |
| --- | --- | --- |
| `mindsprint_profiles_v1` | `String` (JSON array) | Serialized list of `KidProfile` objects |
| `mindsprint_active_profile_v1` | `String` | `id` of the currently selected `KidProfile` |

### `KidProfile` JSON Shape
```json
{
  "id": "kid_1735390000000000",
  "name": "Maya",
  "age": 8,
  "avatarId": "owl",
  "xp": 420,
  "streakDays": 3,
  "lastPlayedDateKey": "2026-12-28",
  "activeDateKeys": ["2026-12-26", "2026-12-27", "2026-12-28"],
  "skillScores": { "math": 290, "reading": 266, "memory": 250, "logic": 274 },
  "skillLevels": { "math": 2, "reading": 2, "memory": 1, "logic": 2 },
  "bestGameScores": { "math": 920, "reading": 760, "memory": 0, "logic": 810 },
  "unlockedBadges": ["first_sprint", "perfect_round", "daily_champion"],
  "dailySprintDateKey": "2026-12-28",
  "completedDailySkills": ["math", "reading", "logic"],
  "recentSessions": [
    {
      "id": "sess_1735390123000000",
      "skill": "math",
      "score": 920,
      "correctCount": 8,
      "totalQuestions": 8,
      "xpEarned": 136,
      "durationSeconds": 48,
      "playedAt": "2026-12-28T13:15:00.000"
    }
  ]
}
```

Corruption resilience: `StorageService.load()` wraps JSON decoding in a `try/catch` and safely falls back to an empty profile list rather than crashing on malformed data.

---

## 6. Design System & Custom Components

Defined in `lib/theme/app_theme.dart` and `lib/widgets/`:

- **Canvas & Surfaces**: Warm light canvas (`#F6F8FC`), crisp white cards (`24px` radius, `1.5px` `#E2E8F0` border), cobalt brand primary (`#4F46E5`), sunshine gold (`#FFB703`), and flame orange (`#FF6B35`).
- **4 Pillar Gradients**:
  - **Math**: Coral/Tangerine (`#FF6B6B` → `#FF8E53`)
  - **Words**: Sky/Cyan (`#0EA5E9` → `#38BDF8`)
  - **Memory**: Berry Purple (`#8B5CF6` → `#A855F7`)
  - **Logic**: Emerald Mint (`#10B981` → `#34D399`)
- **Custom Painted Widgets**:
  - `SparkyMascot`: Bouncy animated character with `happy`, `excited`, `thinking`, and `proud` moods.
  - `SprintButton`: 3D tactile bottom-lip button with press translation and haptic feedback (`HapticFeedback.lightImpact`).
  - `SprintScoreRing`: Animated multi-color `SweepGradient` ring visualizing the 100–1000 MindSprint Score.
  - `ConfettiBurst`: Lightweight `CustomPainter` particle burst triggered on 2+ star completions and Daily Sprint trophies.
