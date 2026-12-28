import 'dart:math';
import '../models/kid_profile.dart';
import '../services/content_database.dart';

/// Shared multiple-choice question used by Rocket Math, Word Spark, Pattern Lab,
/// and English Lessons.
class ChoiceQuestion {
  final String? id;
  final String badge; // e.g., "Quick Sum", "Missing Number", "Odd One Out"
  final String prompt;
  final String? visualHeader; // Big emoji, sequence, or equation display
  final List<String> options;
  final int correctIndex;
  final String explanation;

  const ChoiceQuestion({
    this.id,
    required this.badge,
    required this.prompt,
    this.visualHeader,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });
}

/// Interactive letter-tile unscrambling question for Word Spark.
class ScrambleQuestion {
  final String? id;
  final String badge;
  final String emoji;
  final String hint;
  final String answer; // uppercase
  final List<String> scrambledLetters;

  const ScrambleQuestion({
    this.id,
    required this.badge,
    required this.emoji,
    required this.hint,
    required this.answer,
    required this.scrambledLetters,
  });
}

/// Union item for Word Spark rounds (mixes ChoiceQuestion and ScrambleQuestion).
class WordRound {
  final ChoiceQuestion? choice;
  final ScrambleQuestion? scramble;

  const WordRound.choice(ChoiceQuestion this.choice) : scramble = null;
  const WordRound.scramble(ScrambleQuestion this.scramble) : choice = null;

  bool get isScramble => scramble != null;
  String? get questionId => isScramble ? scramble?.id : choice?.id;
}

/// Round definition for Memory Matrix.
class MemoryRound {
  final int gridSize; // 2, 3, 4, or 5
  final Set<int> targetCells;
  final int previewMillis;
  final String roundLabel;

  const MemoryRound({
    required this.gridSize,
    required this.targetCells,
    required this.previewMillis,
    required this.roundLabel,
  });
}

class MathEngine {
  static List<ChoiceQuestion> generateSession({
    required SkillTier tier,
    required int skillLevel,
    int? count,
    Random? random,
  }) {
    final rng = random ?? Random();
    final total = count ?? (tier == SkillTier.sprout ? 6 : 8);
    final questions = <ChoiceQuestion>[];
    for (var i = 0; i < total; i++) {
      questions.add(_generateOne(tier, skillLevel, i, rng));
    }
    return questions;
  }

  static ChoiceQuestion _generateOne(
    SkillTier tier,
    int level,
    int index,
    Random rng,
  ) {
    final boost = (level - tier.startingSkillLevel).clamp(0, 3);

    switch (tier) {
      case SkillTier.sprout:
        // Ages 3-4: concrete emoji counting, tiny +1/+2 visual adding, bigger group
        final emojis = ['🍎', '⭐', '🐶', '🎈', '🍓', '🦆', '🍪', '🦋'];
        final icon = emojis[rng.nextInt(emojis.length)];
        final mode = index % 3;
        if (mode == 0) {
          final count = 1 + rng.nextInt(5 + (boost > 0 ? 1 : 0));
          final visual = List.filled(count, icon).join(' ');
          return _buildNumericChoice(
            badge: 'Count Together',
            prompt: 'How many $icon do you see?',
            visualHeader: visual,
            answer: count,
            explanation: 'Let\'s count: there are $count $icon!',
            rng: rng,
            minVal: 1,
            maxVal: 8,
          );
        } else if (mode == 1) {
          final a = 1 + rng.nextInt(3);
          final b = 1 + rng.nextInt(2);
          final ans = a + b;
          final visual =
              '${List.filled(a, icon).join()}  +  ${List.filled(b, icon).join()}';
          return _buildNumericChoice(
            badge: 'Tiny Add',
            prompt: 'Count them all together!',
            visualHeader: visual,
            answer: ans,
            explanation: '$a + $b = $ans!',
            rng: rng,
            minVal: 1,
            maxVal: 7,
          );
        } else {
          final nums = <int>{};
          while (nums.length < 4) {
            nums.add(1 + rng.nextInt(6 + boost));
          }
          final list = nums.toList()..shuffle(rng);
          final maxVal = list.reduce(max);
          return ChoiceQuestion(
            badge: 'Big Number',
            prompt: 'Which number is the BIGGEST?',
            visualHeader: '🔎  1 · 2 · 3  🔎',
            options: list.map((n) => '$n').toList(),
            correctIndex: list.indexOf(maxVal),
            explanation: '$maxVal is the biggest number!',
          );
        }

      case SkillTier.explorer:
        final mode = index % 3;
        if (mode == 0) {
          final emojis = ['🍎', '⭐', '🎈', '🍓', '🐟', '🍪'];
          final icon = emojis[rng.nextInt(emojis.length)];
          final a = 1 + rng.nextInt(4 + boost);
          final b = 1 + rng.nextInt(4 + boost);
          final ans = a + b;
          final visual =
              '${List.filled(a, icon).join()}  +  ${List.filled(b, icon).join()}';
          return _buildNumericChoice(
            badge: 'Count & Add',
            prompt: 'How many altogether?',
            visualHeader: visual,
            answer: ans,
            explanation: '$a + $b = $ans',
            rng: rng,
            minVal: 1,
          );
        } else if (mode == 1) {
          final a = 4 + rng.nextInt(6 + boost * 2);
          final b = 1 + rng.nextInt(a - 1);
          final ans = a - b;
          return _buildNumericChoice(
            badge: 'Take Away',
            prompt: 'Solve this quick subtraction:',
            visualHeader: '$a − $b = ?',
            answer: ans,
            explanation: '$a − $b = $ans',
            rng: rng,
            minVal: 0,
          );
        } else {
          final nums = <int>{};
          while (nums.length < 4) {
            nums.add(2 + rng.nextInt(15 + boost * 5));
          }
          final list = nums.toList()..shuffle(rng);
          final maxVal = list.reduce(max);
          return ChoiceQuestion(
            badge: 'Number Scout',
            prompt: 'Which number is the BIGGEST?',
            visualHeader: '🔎  ?  🔎',
            options: list.map((n) => '$n').toList(),
            correctIndex: list.indexOf(maxVal),
            explanation: '$maxVal is the largest number!',
          );
        }

      case SkillTier.adventurer:
        final mode = index % 4;
        if (mode == 0) {
          final isAdd = rng.nextBool();
          if (isAdd) {
            final a = 8 + rng.nextInt(20 + boost * 8);
            final b = 5 + rng.nextInt(18 + boost * 6);
            final ans = a + b;
            return _buildNumericChoice(
              badge: 'Speed Sum',
              prompt: 'What is the total?',
              visualHeader: '$a + $b = ?',
              answer: ans,
              explanation: '$a + $b = $ans',
              rng: rng,
              minVal: 1,
            );
          } else {
            final a = 18 + rng.nextInt(28 + boost * 8);
            final b = 5 + rng.nextInt(a - 6);
            final ans = a - b;
            return _buildNumericChoice(
              badge: 'Quick Subtract',
              prompt: 'Find the difference:',
              visualHeader: '$a − $b = ?',
              answer: ans,
              explanation: '$a − $b = $ans',
              rng: rng,
              minVal: 1,
            );
          }
        } else if (mode == 1) {
          final a = 2 + rng.nextInt(7 + (boost > 2 ? 2 : 0));
          final b = 2 + rng.nextInt(8);
          final ans = a * b;
          return _buildNumericChoice(
            badge: 'Times Rocket',
            prompt: 'Multiply these numbers:',
            visualHeader: '$a × $b = ?',
            answer: ans,
            explanation: '$a × $b = $ans',
            rng: rng,
            minVal: 2,
          );
        } else if (mode == 2) {
          final a = 4 + rng.nextInt(14 + boost * 4);
          final missing = 3 + rng.nextInt(15 + boost * 4);
          final sum = a + missing;
          return _buildNumericChoice(
            badge: 'Mystery Number',
            prompt: 'What number goes in the box?',
            visualHeader: '$a + ⬜ = $sum',
            answer: missing,
            explanation: '$a + $missing = $sum',
            rng: rng,
            minVal: 1,
          );
        } else {
          return _buildExpressionCompare(rng, maxFactor: 7 + boost);
        }

      case SkillTier.champion:
        final mode = index % 4;
        if (mode == 0) {
          if (rng.nextBool()) {
            final divisor = 3 + rng.nextInt(9 + boost);
            final quotient = 4 + rng.nextInt(11 + boost);
            final dividend = divisor * quotient;
            return _buildNumericChoice(
              badge: 'Division Dash',
              prompt: 'Divide evenly:',
              visualHeader: '$dividend ÷ $divisor = ?',
              answer: quotient,
              explanation: '$dividend ÷ $divisor = $quotient',
              rng: rng,
              minVal: 1,
            );
          } else {
            final a = 6 + rng.nextInt(9 + boost * 2);
            final b = 4 + rng.nextInt(9 + boost);
            final ans = a * b;
            return _buildNumericChoice(
              badge: 'Power Multiply',
              prompt: 'Compute quickly:',
              visualHeader: '$a × $b = ?',
              answer: ans,
              explanation: '$a × $b = $ans',
              rng: rng,
              minVal: 4,
            );
          }
        } else if (mode == 1) {
          final a = 2 + rng.nextInt(6 + boost);
          final b = 2 + rng.nextInt(7);
          final c = 3 + rng.nextInt(15 + boost * 3);
          final ans = a * b + c;
          return _buildNumericChoice(
            badge: 'Combo Math',
            prompt: 'Remember: multiply first!',
            visualHeader: '($a × $b) + $c = ?',
            answer: ans,
            explanation: '$a × $b = ${a * b}, then + $c = $ans',
            rng: rng,
            minVal: 2,
          );
        } else if (mode == 2) {
          final a = 4 + rng.nextInt(9 + boost);
          final missing = 3 + rng.nextInt(10 + boost);
          final product = a * missing;
          return _buildNumericChoice(
            badge: 'Algebra Spark',
            prompt: 'Find the missing value:',
            visualHeader: '$a × ⬜ = $product',
            answer: missing,
            explanation: '$a × $missing = $product',
            rng: rng,
            minVal: 1,
          );
        } else {
          return _buildExpressionCompare(rng, maxFactor: 12 + boost * 2);
        }
    }
  }

  static ChoiceQuestion _buildExpressionCompare(
    Random rng, {
    required int maxFactor,
  }) {
    final entries = <MapEntry<String, int>>[];
    final usedValues = <int>{};
    var guard = 0;
    while (entries.length < 4 && guard < 80) {
      guard++;
      final kind = rng.nextInt(3);
      String label;
      int val;
      if (kind == 0) {
        final a = 3 + rng.nextInt(maxFactor);
        final b = 2 + rng.nextInt(maxFactor);
        label = '$a + $b';
        val = a + b;
      } else if (kind == 1) {
        final a = 2 + rng.nextInt(max(3, maxFactor ~/ 2));
        final b = 2 + rng.nextInt(6);
        label = '$a × $b';
        val = a * b;
      } else {
        final a = 15 + rng.nextInt(maxFactor * 2);
        final b = 2 + rng.nextInt(12);
        label = '$a − $b';
        val = a - b;
      }
      if (usedValues.add(val)) {
        entries.add(MapEntry(label, val));
      }
    }
    entries.shuffle(rng);
    var bestIdx = 0;
    for (var i = 1; i < entries.length; i++) {
      if (entries[i].value > entries[bestIdx].value) {
        bestIdx = i;
      }
    }
    return ChoiceQuestion(
      badge: 'Value Battle',
      prompt: 'Which expression has the LARGEST value?',
      visualHeader: '⚖️  Compare  ⚖️',
      options: entries.map((e) => e.key).toList(),
      correctIndex: bestIdx,
      explanation: '${entries[bestIdx].key} = ${entries[bestIdx].value} is largest!',
    );
  }

  static ChoiceQuestion _buildNumericChoice({
    required String badge,
    required String prompt,
    required String visualHeader,
    required int answer,
    required String explanation,
    required Random rng,
    required int minVal,
    int? maxVal,
  }) {
    final optionsSet = <int>{answer};
    final offsets = (maxVal != null
            ? [-2, -1, 1, 2, 3, -3]
            : [-10, -5, -3, -2, -1, 1, 2, 3, 4, 5, 10])
      ..shuffle(rng);
    for (final delta in offsets) {
      if (optionsSet.length >= 4) break;
      final candidate = answer + delta;
      if (candidate >= minVal &&
          (maxVal == null || candidate <= maxVal) &&
          candidate != answer) {
        optionsSet.add(candidate);
      }
    }
    var fallback = minVal;
    while (optionsSet.length < 4) {
      optionsSet.add(fallback++);
    }
    final list = optionsSet.toList()..shuffle(rng);
    return ChoiceQuestion(
      badge: badge,
      prompt: prompt,
      visualHeader: visualHeader,
      options: list.map((e) => '$e').toList(),
      correctIndex: list.indexOf(answer),
      explanation: explanation,
    );
  }
}

class WordEngine {
  /// Primary SQLite-backed generator with per-kid anti-repeat prioritization.
  static Future<List<WordRound>> generateFromDb({
    required ContentDatabase db,
    required SkillTier tier,
    required String profileId,
    int? count,
    Random? random,
  }) async {
    final rng = random ?? Random();
    final total = count ?? (tier == SkillTier.sprout ? 6 : 7);
    final scrambleTarget = tier == SkillTier.sprout ? 2 : 3;
    final choiceTarget = total - scrambleTarget;

    final choices = await db.getAdaptiveChoiceQuestions(
      skill: 'reading',
      tier: tier,
      profileId: profileId,
      limit: choiceTarget,
      random: rng,
    );
    final scrambles = await db.getAdaptiveScrambles(
      tier: tier,
      profileId: profileId,
      limit: scrambleTarget,
      random: rng,
    );

    if (choices.isEmpty && scrambles.isEmpty) {
      return generateSession(
        tier: tier,
        skillLevel: tier.startingSkillLevel,
        count: total,
        random: rng,
      );
    }

    final rounds = <WordRound>[];
    var cIdx = 0;
    var sIdx = 0;
    for (var i = 0; i < total; i++) {
      final pickScramble = (i.isOdd && sIdx < scrambles.length);
      if (pickScramble) {
        rounds.add(WordRound.scramble(scrambles[sIdx++]));
      } else if (cIdx < choices.length) {
        rounds.add(WordRound.choice(choices[cIdx++]));
      } else if (sIdx < scrambles.length) {
        rounds.add(WordRound.scramble(scrambles[sIdx++]));
      }
    }
    return rounds;
  }

  /// Synchronous fallback generator (used when SQLite isn't loaded yet).
  static List<WordRound> generateSession({
    required SkillTier tier,
    required int skillLevel,
    int? count,
    Random? random,
  }) {
    final rng = random ?? Random();
    final total = count ?? (tier == SkillTier.sprout ? 6 : 7);
    final choices = List<ChoiceQuestion>.from(_fallbackChoicesFor(tier))
      ..shuffle(rng);
    final scrambles = List<_ScrambleSeed>.from(_fallbackScramblesFor(tier))
      ..shuffle(rng);

    final rounds = <WordRound>[];
    var choiceIdx = 0;
    var scrambleIdx = 0;

    for (var i = 0; i < total; i++) {
      final useScramble = (i == 1 || i == 3 || (i == 5 && tier != SkillTier.sprout)) &&
          scrambleIdx < scrambles.length;
      if (useScramble) {
        final seed = scrambles[scrambleIdx++];
        rounds.add(WordRound.scramble(_makeScramble(seed, rng)));
      } else if (choiceIdx < choices.length) {
        rounds.add(WordRound.choice(_shuffleOptions(choices[choiceIdx++], rng)));
      }
    }
    return rounds;
  }

  static ChoiceQuestion _shuffleOptions(ChoiceQuestion q, Random rng) {
    final correctText = q.options[q.correctIndex];
    final shuffled = List<String>.from(q.options)..shuffle(rng);
    return ChoiceQuestion(
      id: q.id,
      badge: q.badge,
      prompt: q.prompt,
      visualHeader: q.visualHeader,
      options: shuffled,
      correctIndex: shuffled.indexOf(correctText),
      explanation: q.explanation,
    );
  }

  static ScrambleQuestion _makeScramble(_ScrambleSeed seed, Random rng) {
    final letters = seed.word.toUpperCase().split('');
    final scrambled = List<String>.from(letters);
    var attempts = 0;
    while (scrambled.join() == seed.word.toUpperCase() && attempts < 10) {
      scrambled.shuffle(rng);
      attempts++;
    }
    return ScrambleQuestion(
      badge: 'Word Builder',
      emoji: seed.emoji,
      hint: seed.hint,
      answer: seed.word.toUpperCase(),
      scrambledLetters: scrambled,
    );
  }

  static List<ChoiceQuestion> _fallbackChoicesFor(SkillTier tier) {
    switch (tier) {
      case SkillTier.sprout:
        return const [
          ChoiceQuestion(
            badge: 'Picture Match',
            prompt: 'Which word matches this picture?',
            visualHeader: '🐱',
            options: ['CAT', 'DOG', 'BUS', 'SUN'],
            correctIndex: 0,
            explanation: '🐱 is a CAT!',
          ),
          ChoiceQuestion(
            badge: 'Animal Sounds',
            prompt: 'Which animal says MOO?',
            visualHeader: '🔊  MOO!',
            options: ['🐄 Cow', '🐶 Dog', '🐸 Frog', '🐦 Bird'],
            correctIndex: 0,
            explanation: 'A Cow says MOO!',
          ),
          ChoiceQuestion(
            badge: 'Color Words',
            prompt: 'What color is a BANANA?',
            visualHeader: '🍌',
            options: ['🟡 Yellow', '🔵 Blue', '🟣 Purple', '⚫ Black'],
            correctIndex: 0,
            explanation: 'Bananas are bright Yellow!',
          ),
          ChoiceQuestion(
            badge: 'ABC Phonics',
            prompt: 'Which picture starts with A?',
            visualHeader: '🅰️  A',
            options: ['🍎 Apple', '🐶 Dog', '🚌 Bus', '🐟 Fish'],
            correctIndex: 0,
            explanation: 'Apple starts with A!',
          ),
        ];
      case SkillTier.explorer:
        return const [
          ChoiceQuestion(
            badge: 'Picture Match',
            prompt: 'Which word matches this picture?',
            visualHeader: '🐶',
            options: ['DOG', 'CAT', 'SUN', 'BUS'],
            correctIndex: 0,
            explanation: '🐶 is a DOG!',
          ),
          ChoiceQuestion(
            badge: 'Rhyme Time',
            prompt: 'Which word rhymes with CAT?',
            visualHeader: '🐱  CAT',
            options: ['HAT', 'DOG', 'PIG', 'CUP'],
            correctIndex: 0,
            explanation: 'CAT and HAT end with -AT!',
          ),
          ChoiceQuestion(
            badge: 'Opposites',
            prompt: 'What is the opposite of HOT?',
            visualHeader: '🔥  ↔️  ?',
            options: ['COLD', 'TALL', 'FAST', 'LOUD'],
            correctIndex: 0,
            explanation: 'COLD is the opposite of HOT!',
          ),
          ChoiceQuestion(
            badge: 'Rhyme Time',
            prompt: 'Which word rhymes with BEE?',
            visualHeader: '🐝  BEE',
            options: ['TREE', 'FROG', 'BOOK', 'STAR'],
            correctIndex: 0,
            explanation: 'BEE and TREE rhyme!',
          ),
        ];
      case SkillTier.adventurer:
        return const [
          ChoiceQuestion(
            badge: 'Synonym Match',
            prompt: 'Which word means almost the same as HAPPY?',
            visualHeader: '😊  HAPPY',
            options: ['Joyful', 'Sleepy', 'Angry', 'Tiny'],
            correctIndex: 0,
            explanation: 'Joyful means full of happiness!',
          ),
          ChoiceQuestion(
            badge: 'Opposites',
            prompt: 'What is the opposite of ANCIENT?',
            visualHeader: '🏛️  ANCIENT',
            options: ['Modern', 'Broken', 'Giant', 'Heavy'],
            correctIndex: 0,
            explanation: 'Ancient means very old; Modern means new!',
          ),
          ChoiceQuestion(
            badge: 'Sentence Spark',
            prompt: 'The cheetah ran so ___ that nobody could catch it.',
            visualHeader: '🐆  Fill the blank',
            options: ['swiftly', 'quietly', 'softly', 'slowly'],
            correctIndex: 0,
            explanation: 'Swiftly means very fast!',
          ),
          ChoiceQuestion(
            badge: 'Synonym Match',
            prompt: 'Which word means almost the same as BRAVE?',
            visualHeader: '🛡️  BRAVE',
            options: ['Courageous', 'Shy', 'Clumsy', 'Quiet'],
            correctIndex: 0,
            explanation: 'Courageous means brave and fearless!',
          ),
        ];
      case SkillTier.champion:
        return const [
          ChoiceQuestion(
            badge: 'Vocab Boost',
            prompt: 'What does ILLUMINATE mean?',
            visualHeader: '💡  ILLUMINATE',
            options: ['Light up', 'Freeze solid', 'Whisper softly', 'Hide quickly'],
            correctIndex: 0,
            explanation: 'Illuminate means to brighten or light up!',
          ),
          ChoiceQuestion(
            badge: 'Antonym Challenge',
            prompt: 'Which word is the opposite of SCARCE?',
            visualHeader: '⚖️  SCARCE',
            options: ['Abundant', 'Fragile', 'Hollow', 'Distant'],
            correctIndex: 0,
            explanation: 'Scarce means rare; Abundant means plentiful!',
          ),
          ChoiceQuestion(
            badge: 'Precision Word',
            prompt: 'The scientist made a careful ___ before testing the rocket.',
            visualHeader: '🔬  Fill the blank',
            options: ['hypothesis', 'melody', 'sculpture', 'vacation'],
            correctIndex: 0,
            explanation: 'A hypothesis is an educated scientific prediction!',
          ),
          ChoiceQuestion(
            badge: 'Antonym Challenge',
            prompt: 'What is the opposite of OPAQUE?',
            visualHeader: '🪟  OPAQUE',
            options: ['Transparent', 'Solid', 'Ancient', 'Bitter'],
            correctIndex: 0,
            explanation: 'Opaque blocks light; Transparent lets light through!',
          ),
        ];
    }
  }

  static List<_ScrambleSeed> _fallbackScramblesFor(SkillTier tier) {
    switch (tier) {
      case SkillTier.sprout:
        return const [
          _ScrambleSeed(word: 'CAT', emoji: '🐱', hint: 'Purrs and says meow'),
          _ScrambleSeed(word: 'DOG', emoji: '🐶', hint: 'Wags its tail and barks'),
          _ScrambleSeed(word: 'SUN', emoji: '☀️', hint: 'Bright in the daytime sky'),
        ];
      case SkillTier.explorer:
        return const [
          _ScrambleSeed(word: 'STAR', emoji: '⭐', hint: 'Shines in the night sky'),
          _ScrambleSeed(word: 'FISH', emoji: '🐟', hint: 'Swims in the water'),
          _ScrambleSeed(word: 'CAKE', emoji: '🎂', hint: 'Yummy birthday treat'),
        ];
      case SkillTier.adventurer:
        return const [
          _ScrambleSeed(word: 'PLANET', emoji: '🪐', hint: 'Orbits around a star'),
          _ScrambleSeed(word: 'ROCKET', emoji: '🚀', hint: 'Blasts into outer space'),
          _ScrambleSeed(word: 'CASTLE', emoji: '🏰', hint: 'Home for kings and queens'),
        ];
      case SkillTier.champion:
        return const [
          _ScrambleSeed(word: 'GALAXY', emoji: '🌌', hint: 'Billions of stars together'),
          _ScrambleSeed(word: 'COMPASS', emoji: '🧭', hint: 'Points toward magnetic north'),
          _ScrambleSeed(word: 'VOLCANO', emoji: '🌋', hint: 'Mountain that erupts lava'),
        ];
    }
  }
}

class _ScrambleSeed {
  final String word;
  final String emoji;
  final String hint;
  const _ScrambleSeed({
    required this.word,
    required this.emoji,
    required this.hint,
  });
}

class MemoryEngine {
  static List<MemoryRound> generateSession({
    required SkillTier tier,
    required int skillLevel,
    int rounds = 5,
    Random? random,
  }) {
    final rng = random ?? Random();
    final levelBoost = (skillLevel - tier.startingSkillLevel).clamp(0, 2);
    final result = <MemoryRound>[];

    for (var i = 0; i < rounds; i++) {
      int gridSize;
      int tiles;
      int previewMs;

      switch (tier) {
        case SkillTier.sprout:
          // Ages 3-4: super friendly 2x2 grid -> gentle 3x3 grid
          gridSize = i < 3 ? 2 : 3;
          tiles = gridSize == 2 ? (i == 0 ? 2 : 2 + (i >= 2 ? 1 : 0)) : 3;
          previewMs = 3100 - (i * 120);
        case SkillTier.explorer:
          gridSize = 3;
          tiles = (3 + (i ~/ 2) + (levelBoost > 0 ? 1 : 0)).clamp(3, 5);
          previewMs = 2600 - (i * 120);
        case SkillTier.adventurer:
          gridSize = i < 2 ? 3 : 4;
          tiles = (4 + (i ~/ 2) + levelBoost).clamp(4, gridSize == 3 ? 5 : 7);
          previewMs = 2150 - (i * 100);
        case SkillTier.champion:
          gridSize = i < 3 ? 4 : 5;
          tiles = (5 + i + levelBoost).clamp(5, gridSize == 4 ? 8 : 10);
          previewMs = 1850 - (i * 90);
      }

      final totalCells = gridSize * gridSize;
      final targets = <int>{};
      while (targets.length < tiles) {
        targets.add(rng.nextInt(totalCells));
      }

      result.add(
        MemoryRound(
          gridSize: gridSize,
          targetCells: targets,
          previewMillis: previewMs.clamp(1200, 3200),
          roundLabel: 'Pattern ${i + 1} of $rounds • $tiles glowing tiles',
        ),
      );
    }
    return result;
  }
}

class LogicEngine {
  /// Primary SQLite-backed generator combining procedural sequences with SQLite logic puzzles.
  static Future<List<ChoiceQuestion>> generateFromDb({
    required ContentDatabase db,
    required SkillTier tier,
    required int skillLevel,
    required String profileId,
    int? count,
    Random? random,
  }) async {
    final rng = random ?? Random();
    final total = count ?? (tier == SkillTier.sprout ? 6 : 7);

    final dbLogic = await db.getAdaptiveChoiceQuestions(
      skill: 'logic',
      tier: tier,
      profileId: profileId,
      limit: 4,
      random: rng,
    );

    final procedural = <ChoiceQuestion>[
      ..._generateNumberSequences(tier, skillLevel, rng),
      ..._generateShapePatterns(tier, rng),
    ]..shuffle(rng);

    final pool = <ChoiceQuestion>[
      ...dbLogic,
      ...procedural.take(max(3, total - dbLogic.length)),
    ]..shuffle(rng);

    return pool.take(total).map((q) {
      final correct = q.options[q.correctIndex];
      final shuffled = List<String>.from(q.options)..shuffle(rng);
      return ChoiceQuestion(
        id: q.id,
        badge: q.badge,
        prompt: q.prompt,
        visualHeader: q.visualHeader,
        options: shuffled,
        correctIndex: shuffled.indexOf(correct),
        explanation: q.explanation,
      );
    }).toList();
  }

  /// Synchronous generator (used in unit tests and fallback paths).
  static List<ChoiceQuestion> generateSession({
    required SkillTier tier,
    required int skillLevel,
    int? count,
    Random? random,
  }) {
    final rng = random ?? Random();
    final total = count ?? (tier == SkillTier.sprout ? 6 : 7);
    final pool = <ChoiceQuestion>[
      ..._generateNumberSequences(tier, skillLevel, rng),
      ..._generateShapePatterns(tier, rng),
      ..._fallbackOddOneOutFor(tier),
    ]..shuffle(rng);

    return pool.take(total).map((q) {
      final correct = q.options[q.correctIndex];
      final shuffled = List<String>.from(q.options)..shuffle(rng);
      return ChoiceQuestion(
        id: q.id,
        badge: q.badge,
        prompt: q.prompt,
        visualHeader: q.visualHeader,
        options: shuffled,
        correctIndex: shuffled.indexOf(correct),
        explanation: q.explanation,
      );
    }).toList();
  }

  static List<ChoiceQuestion> _generateNumberSequences(
    SkillTier tier,
    int level,
    Random rng,
  ) {
    final list = <ChoiceQuestion>[];
    if (tier == SkillTier.sprout) {
      // Simple counting up by +1 (1, 2, 3, ?)
      final start = 1 + rng.nextInt(3);
      final seq = List.generate(3, (i) => start + i);
      final ans = start + 3;
      list.add(_seqChoice(seq, ans, 'Counting up: ${seq.join(', ')}, $ans!', rng));
    } else if (tier == SkillTier.explorer) {
      for (final step in [1, 2]) {
        final start = 1 + rng.nextInt(5);
        final seq = List.generate(4, (i) => start + i * step);
        final ans = start + 4 * step;
        list.add(_seqChoice(seq, ans, 'Each number adds +$step!', rng));
      }
    } else if (tier == SkillTier.adventurer) {
      for (final step in [3, 5, 4]) {
        final start = 2 + rng.nextInt(10);
        final seq = List.generate(4, (i) => start + i * step);
        final ans = start + 4 * step;
        list.add(_seqChoice(seq, ans, 'Add +$step each time!', rng));
      }
      final start = 2 + rng.nextInt(2);
      final seq = [start, start * 2, start * 4, start * 8];
      list.add(_seqChoice(seq, start * 16, 'Each number doubles (×2)!', rng));
    } else {
      final start = 2 + rng.nextInt(5);
      final seq = [start, start + 2, start + 6, start + 12];
      final ans = start + 20;
      list.add(_seqChoice(seq, ans, 'Differences grow: +2, +4, +6, +8!', rng));

      list.add(_seqChoice(const [1, 4, 9, 16], 25, 'Square numbers: 1², 2², 3², 4², 5²!', rng));

      final a = 2 + rng.nextInt(3);
      final b = a + 1 + rng.nextInt(2);
      final c = a + b;
      final d = b + c;
      list.add(_seqChoice([a, b, c, d], c + d, 'Add the previous two numbers!', rng));
    }
    return list;
  }

  static ChoiceQuestion _seqChoice(
    List<int> seq,
    int answer,
    String explanation,
    Random rng,
  ) {
    final set = <int>{answer};
    for (final delta in [-2, -1, 1, 2, 3, 5]) {
      if (set.length >= 4) break;
      if (answer + delta > 0) set.add(answer + delta);
    }
    var fill = answer + 1;
    while (set.length < 4) {
      set.add(fill++);
    }
    final opts = set.toList()..shuffle(rng);
    return ChoiceQuestion(
      badge: 'Number Trail',
      prompt: 'What number comes next?',
      visualHeader: '${seq.join(', ')}, ?',
      options: opts.map((e) => '$e').toList(),
      correctIndex: opts.indexOf(answer),
      explanation: explanation,
    );
  }

  static List<ChoiceQuestion> _generateShapePatterns(
    SkillTier tier,
    Random rng,
  ) {
    final sets = [
      ['🔴', '🔵', '🟡', '🟢'],
      ['⭐', '🌙', '☀️', '☁️'],
      ['🔺', '🟦', '🟣', '🔶'],
      ['🍎', '🍌', '🍇', '🍉'],
    ]..shuffle(rng);

    final out = <ChoiceQuestion>[];
    for (var i = 0; i < 3; i++) {
      final symbols = List<String>.from(sets[i % sets.length])..shuffle(rng);
      final a = symbols[0];
      final b = symbols[1];
      final c = symbols[2];

      String seq;
      String answer;
      String explain;

      if (tier == SkillTier.sprout || tier == SkillTier.explorer) {
        seq = '$a  $b  $a  $b  ?';
        answer = a;
        explain = 'The pattern alternates $a then $b!';
      } else if (tier == SkillTier.adventurer) {
        seq = '$a  $b  $c  $a  $b  ?';
        answer = c;
        explain = 'The repeating trio is $a $b $c!';
      } else {
        seq = '$a  $b  $b  $c  $a  $b  $b  ?';
        answer = c;
        explain = 'Every cycle goes $a, two $b, then $c!';
      }

      out.add(
        ChoiceQuestion(
          badge: 'Pattern Detective',
          prompt: 'Which symbol comes next?',
          visualHeader: seq,
          options: symbols,
          correctIndex: symbols.indexOf(answer),
          explanation: explain,
        ),
      );
    }
    return out;
  }

  static List<ChoiceQuestion> _fallbackOddOneOutFor(SkillTier tier) {
    switch (tier) {
      case SkillTier.sprout:
        return const [
          ChoiceQuestion(
            badge: 'Odd One Out',
            prompt: 'Which one is NOT an animal?',
            visualHeader: '🔎  Find the different one',
            options: ['🚗 Car', '🐶 Dog', '🐱 Cat', '🐷 Pig'],
            correctIndex: 0,
            explanation: 'A Car is a vehicle; the others are animals!',
          ),
          ChoiceQuestion(
            badge: 'Odd One Out',
            prompt: 'Which one can you NOT eat?',
            visualHeader: '🔎  Yummy or Not?',
            options: ['⚽ Ball', '🍎 Apple', '🍌 Banana', '🍪 Cookie'],
            correctIndex: 0,
            explanation: 'You play with a Ball; the others are foods!',
          ),
        ];
      case SkillTier.explorer:
        return const [
          ChoiceQuestion(
            badge: 'Odd One Out',
            prompt: 'Which one does NOT belong?',
            visualHeader: '🔎  Spot the different one',
            options: ['🚗 Car', '🍎 Apple', '🍌 Banana', '🍇 Grapes'],
            correctIndex: 0,
            explanation: 'Car is a vehicle; the others are fruits!',
          ),
          ChoiceQuestion(
            badge: 'Odd One Out',
            prompt: 'Which one does NOT belong?',
            visualHeader: '🔎  Spot the different one',
            options: ['✈️ Plane', '🐶 Dog', '🐱 Cat', '🐰 Rabbit'],
            correctIndex: 0,
            explanation: 'Plane flies in the sky; the others are pets!',
          ),
        ];
      case SkillTier.adventurer:
        return const [
          ChoiceQuestion(
            badge: 'Odd One Out',
            prompt: 'Three belong together. Which one is different?',
            visualHeader: '🧩  Logic Sort',
            options: ['🌊 Ocean', '🪐 Saturn', '🔴 Mars', '🌍 Earth'],
            correctIndex: 0,
            explanation: 'Saturn, Mars, and Earth are planets; Ocean is water!',
          ),
          ChoiceQuestion(
            badge: 'Odd One Out',
            prompt: 'Which shape is different?',
            visualHeader: '🧩  Geometry Sort',
            options: ['⚪ Circle', '🔺 Triangle', '🟦 Square', '⬡ Hexagon'],
            correctIndex: 0,
            explanation: 'A circle has no straight sides or corners!',
          ),
        ];
      case SkillTier.champion:
        return const [
          ChoiceQuestion(
            badge: 'Odd One Out',
            prompt: 'Which number does NOT belong?',
            visualHeader: '🔢  Number Logic',
            options: ['15', '7', '11', '13'],
            correctIndex: 0,
            explanation: '7, 11, and 13 are prime numbers; 15 = 3 × 5!',
          ),
          ChoiceQuestion(
            badge: 'Analogy Lab',
            prompt: 'BOOK is to READ as TELESCOPE is to...',
            visualHeader: '🔭  Analogy',
            options: ['Observe', 'Paint', 'Listen', 'Cook'],
            correctIndex: 0,
            explanation: 'You read a book and observe with a telescope!',
          ),
        ];
    }
  }
}
