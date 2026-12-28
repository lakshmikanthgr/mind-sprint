# MindSprint Content & Curriculum Guide

This document details MindSprint's educational content, age-adaptive tracks, game mechanics, progression/gamification rules, and how to expand the question banks or add new mini-games.

---

## 1. Adaptive Age Tracks (Ages 5–12)

Each kid profile selects an exact age (`5` through `12`), which maps to an `AgeBand` in `lib/models/kid_profile.dart`:

| Age Band | Ages | Starting Skill Score | Focus & Cognitive Style |
| --- | --- | --- | --- |
| **Explorer** | 5–6 | 200 | Concrete visual counting, phonics/picture words, 3×3 memory grids, ABAB shape patterns |
| **Adventurer** | 7–9 | 250 | Mental arithmetic & times tables, spelling/synonyms/context clues, 3×3–4×4 memory grids, skip-counting & category logic |
| **Champion** | 10–12 | 300 | Clean division, order of operations & missing factors, rich vocabulary & 6–8 letter scrambles, 4×4–5×5 grids, squares/Fibonacci/analogies |

### Dynamic Mastery Scaling (Levels 1–10)
In addition to age band, each skill independently tracks a `skillLevel` (`1..10`):
- **Accuracy ≥ 80%**: Skill level increments by `+1` (up to `10`), increasing numeric ranges, tile counts, or preview speed.
- **Accuracy < 40%**: Skill level eases down by `-1` (floor `1`) so kids stay challenged without getting frustrated.
- **Parent Override**: Parents can adjust a child's age track anytime from the math-gated Parent Summary tab.

---

## 2. The Four Brain-Training Games

All generators live in `lib/games/game_engine.dart` and run inside `lib/screens/game_play_screen.dart`.

### 2.1 Rocket Math (`SkillType.math`)
- **Length**: 8 rounds per session.
- **Mechanic**: 4-option multiple choice with smart, non-duplicate numeric distractors and learning explanations on missed answers.
- **Modes by Age Band**:
  - *Explorer (5–6)*: Emoji visual addition (`🍎🍎 + 🍎🍎🍎`), gentle single-digit subtraction, "Which number is BIGGEST?"
  - *Adventurer (7–9)*: Speed sums & subtraction up to 50+, multiplication tables, missing addend (`7 + ⬜ = 15`), expression value comparison (`4 + 5` vs `3 × 4`).
  - *Champion (10–12)*: Clean division, larger multiplication, combo order-of-operations (`(a × b) + c`), missing factor algebra (`6 × ⬜ = 54`), advanced expression battles.

### 2.2 Word Spark (`SkillType.reading`)
- **Length**: 7 rounds per session (4 multiple-choice rounds + 3 interactive **Word Builder** letter-tile scramble rounds).
- **Mechanics**:
  - *Choice Rounds*: Picture-to-word match, rhymes, opposites, synonyms, fill-in-the-blank context sentences, and vocabulary definitions.
  - *Word Builder Rounds*: Shows an emoji + clue + scrambled tactile letter tiles. Kids tap tiles to fill slots, tap slots to return letters, and press **Check Word**.
- **Sample Content by Age Band**:
  - *Explorer (5–6)*: Picture match (`🐶 -> DOG`), rhymes (`CAT/HAT`, `BEE/TREE`), 4-letter scrambles (`STAR`, `FISH`, `CAKE`, `MOON`, `DUCK`, `BEAR`).
  - *Adventurer (7–9)*: Synonyms (`HAPPY -> Joyful`, `BRAVE -> Courageous`), antonyms (`ANCIENT -> Modern`), context clues (`swiftly`, `magnifier`), 6-letter scrambles (`PLANET`, `ROCKET`, `JUNGLE`, `PUZZLE`, `CASTLE`, `PIRATE`).
  - *Champion (10–12)*: Rich vocabulary (`ILLUMINATE`, `RESILIENT`, `METICULOUS`, `OPAQUE`, `SCARCE`), precision fill-in-the-blank (`hypothesis`, `treacherous`), 6–7 letter scrambles (`GALAXY`, `COMPASS`, `VOLCANO`, `MYSTERY`, `GRAVITY`, `CRYSTAL`).

### 2.3 Memory Matrix (`SkillType.memory`)
- **Length**: 5 progressive rounds per session.
- **Mechanic**:
  1. **Memorize phase**: Target tiles glow with sparkles for `previewMillis` (`1200ms–2600ms`).
  2. **Recall phase**: Tiles turn blank; kid taps all remembered positions.
  3. **Feedback**: Correct taps turn emerald with stars; a wrong tap ends the round and reveals missed targets in warm gold so the child sees the full pattern.
- **Progression by Age Band**:
  - *Explorer (5–6)*: 3×3 grid, 3–5 tiles, ~2.1–2.6s preview.
  - *Adventurer (7–9)*: 3×3 → 4×4 grid, 4–7 tiles, ~1.7–2.15s preview.
  - *Champion (10–12)*: 4×4 → 5×5 grid, 5–10 tiles, ~1.4–1.85s preview.

### 2.4 Pattern Lab (`SkillType.logic`)
- **Length**: 7 rounds per session.
- **Modes by Age Band**:
  - *Explorer (5–6)*: +1/+2 number trails, ABAB emoji/shape sequences, everyday odd-one-out (e.g., Car vs. Fruits).
  - *Adventurer (7–9)*: +3/+4/+5 skip-counting & doubling (`×2`), ABC repeating trios, category/geometry odd-one-out (e.g., Circle vs. Polygons, Spider vs. Birds).
  - *Champion (10–12)*: Growing-difference sequences (`+2, +4, +6, +8`), square numbers (`1, 4, 9, 16, ?`), Fibonacci-like sums, ABBC cycles, prime-number/science odd-one-out, and verbal analogies (`BOOK : READ :: TELESCOPE : Observe`).

---

## 3. Daily Sprint, Scoring, Streaks & Badges

### Daily Sprint Selection
`AppState.dailySprintSkillsFor` deterministically selects **3 distinct skills** out of 4 each day using a hash of `(year, month, day, profileId)`. Completing all 3 awards a **+100 Bonus XP** celebration banner and unlocks the **Daily Champion** badge.

### In-Game Scoring & Combos
- **Choice rounds**: `+100` base points + `20 × (combo - 1)` streak bonus.
- **Word Scramble rounds**: `+120` base points + `25 × (combo - 1)` streak bonus.
- **Memory Matrix rounds**: `+140` base points + `30 × (combo - 1)` streak bonus.

### Post-Game Rewards
- **Star Rating**: 3 stars (`≥ 90%`), 2 stars (`≥ 65%`), 1 star (`< 65%` — encouraging kids for finishing).
- **XP Formula**: `35 + round(accuracy × 65) + (score ~/ 25)` (+100 if Daily Sprint completed).
- **Overall Level**: Every `250 XP` advances `Explorer Level` by 1.
- **MindSprint Score (100–1000)**: Average of the 4 pillar scores. Each completed game always rewards growth (`+24` for ≥90%, `+16` for ≥75%, `+8` for ≥50%, `+3` for trying).
- **Daily Streak**: Increments when playing on consecutive calendar days (`YYYY-MM-DD`); playing multiple games on the same day preserves the streak.

### Unlockable Badges (8 Total)

| Badge ID | Title | Unlock Condition |
| --- | --- | --- |
| `first_sprint` | First Spark ⚡ | Complete your first brain game |
| `daily_champion` | Daily Champion 🏆 | Finish all 3 games in a Daily Sprint |
| `perfect_round` | Bullseye! 🎯 | Achieve 100% accuracy in any game |
| `streak_3` | 3-Day Streak 🔥 | Train 3 days in a row |
| `math_whiz` | Rocket Pilot 🚀 | Reach Level 3 in Rocket Math |
| `word_wizard` | Word Wizard 📖 | Reach Level 3 in Word Spark |
| `memory_master` | Memory Ace 🧠 | Reach Level 3 in Memory Matrix |
| `logic_legend` | Puzzle Pro 🧩 | Reach Level 3 in Pattern Lab |

---

## 4. Extending Content & Adding New Games

### Adding New Questions to Existing Games
- **Word Spark**: Add entries to `_choicesFor(AgeBand)` or `_scramblesFor(AgeBand)` in `lib/games/game_engine.dart`. Answer options are automatically shuffled at runtime, so keep the correct option at `correctIndex: 0`.
- **Pattern Lab**: Add new `ChoiceQuestion` items to `_oddOneOutFor(AgeBand)` or add sequence generators inside `_generateNumberSequences`.
- **Rocket Math**: Add new mode branches inside `MathEngine._generateOne`.

### Adding a New Skill Pillar or Mini-Game
1. Add a value to `SkillType` in `lib/models/skill_type.dart` with its label, game title, gradient, and icon.
2. Create a generator class in `lib/games/game_engine.dart`.
3. Add its rendering branch in `GamePlayScreen._buildActiveGameBody` (`lib/screens/game_play_screen.dart`).
4. Add unit tests for all 3 `AgeBand` values in `test/widget_test.dart`.
