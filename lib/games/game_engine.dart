import 'dart:math';
import '../models/kid_profile.dart';

/// Shared multiple-choice question used by Rocket Math, Word Spark, and Pattern Lab.
class ChoiceQuestion {
  final String badge; // e.g., "Quick Sum", "Missing Number", "Odd One Out"
  final String prompt;
  final String? visualHeader; // Big emoji, sequence, or equation display
  final List<String> options;
  final int correctIndex;
  final String explanation;

  const ChoiceQuestion({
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
  final String badge;
  final String emoji;
  final String hint;
  final String answer; // uppercase
  final List<String> scrambledLetters;

  const ScrambleQuestion({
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
}

/// Round definition for Memory Matrix.
class MemoryRound {
  final int gridSize; // 3, 4, or 5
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
    required AgeBand ageBand,
    required int skillLevel,
    int count = 8,
    Random? random,
  }) {
    final rng = random ?? Random();
    final questions = <ChoiceQuestion>[];
    for (var i = 0; i < count; i++) {
      questions.add(_generateOne(ageBand, skillLevel, i, rng));
    }
    return questions;
  }

  static ChoiceQuestion _generateOne(
    AgeBand band,
    int level,
    int index,
    Random rng,
  ) {
    final boost = ((level - 1) ~/ 2).clamp(0, 4);

    switch (band) {
      case AgeBand.explorer:
        final mode = index % 3;
        if (mode == 0) {
          // Visual emoji addition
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
          // Gentle subtraction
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
          // Biggest number comparison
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

      case AgeBand.adventurer:
        final mode = index % 4;
        if (mode == 0) {
          // Addition or subtraction up to 50+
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
          // Multiplication tables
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
          // Missing addend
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
          // Compare expressions
          return _buildExpressionCompare(rng, maxFactor: 7 + boost);
        }

      case AgeBand.champion:
        final mode = index % 4;
        if (mode == 0) {
          // Clean division or larger multiplication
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
          // Order of operations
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
          // Missing factor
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
          // Compare expressions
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
  }) {
    final optionsSet = <int>{answer};
    final offsets = [-10, -5, -3, -2, -1, 1, 2, 3, 4, 5, 10]..shuffle(rng);
    for (final delta in offsets) {
      if (optionsSet.length >= 4) break;
      final candidate = answer + delta;
      if (candidate >= minVal && candidate != answer) {
        optionsSet.add(candidate);
      }
    }
    var fallback = answer + 1;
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
  static List<WordRound> generateSession({
    required AgeBand ageBand,
    required int skillLevel,
    int count = 7,
    Random? random,
  }) {
    final rng = random ?? Random();
    final choices = List<ChoiceQuestion>.from(_choicesFor(ageBand))..shuffle(rng);
    final scrambles = List<_ScrambleSeed>.from(_scramblesFor(ageBand))
      ..shuffle(rng);

    final rounds = <WordRound>[];
    var choiceIdx = 0;
    var scrambleIdx = 0;

    for (var i = 0; i < count; i++) {
      // Alternate nicely: ~3 word scrambles and ~4 choice questions per session
      final useScramble = (i == 1 || i == 3 || i == 5) &&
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

  static List<ChoiceQuestion> _choicesFor(AgeBand band) {
    switch (band) {
      case AgeBand.explorer:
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
            explanation: 'CAT and HAT end with the same -AT sound!',
          ),
          ChoiceQuestion(
            badge: 'Picture Match',
            prompt: 'Pick the word for this picture:',
            visualHeader: '🌞',
            options: ['SUN', 'BUG', 'PEN', 'BOX'],
            correctIndex: 0,
            explanation: '🌞 is the SUN!',
          ),
          ChoiceQuestion(
            badge: 'Rhyme Time',
            prompt: 'Which word rhymes with BEE?',
            visualHeader: '🐝  BEE',
            options: ['TREE', 'FROG', 'BOOK', 'STAR'],
            correctIndex: 0,
            explanation: 'BEE and TREE rhyme!',
          ),
          ChoiceQuestion(
            badge: 'First Letter',
            prompt: 'Which word starts with the letter B?',
            visualHeader: '🔤  B',
            options: ['BALL', 'FISH', 'MOON', 'DUCK'],
            correctIndex: 0,
            explanation: 'BALL starts with B!',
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
            badge: 'Picture Match',
            prompt: 'Which word matches this picture?',
            visualHeader: '🐸',
            options: ['FROG', 'BIRD', 'BEAR', 'FISH'],
            correctIndex: 0,
            explanation: '🐸 is a FROG!',
          ),
        ];

      case AgeBand.adventurer:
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
            badge: 'Word Meaning',
            prompt: 'If a puppy is CURIOUS, it wants to...',
            visualHeader: '🔍  CURIOUS',
            options: ['Explore & learn', 'Take a nap', 'Hide away', 'Bark loudly'],
            correctIndex: 0,
            explanation: 'Being curious means eager to explore and learn!',
          ),
          ChoiceQuestion(
            badge: 'Synonym Match',
            prompt: 'Which word means almost the same as BRAVE?',
            visualHeader: '🛡️  BRAVE',
            options: ['Courageous', 'Shy', 'Clumsy', 'Quiet'],
            correctIndex: 0,
            explanation: 'Courageous means brave and fearless!',
          ),
          ChoiceQuestion(
            badge: 'Sentence Spark',
            prompt: 'She used a ___ to look closely at the tiny ladybug.',
            visualHeader: '🐞  Fill the blank',
            options: ['magnifier', 'pillow', 'umbrella', 'blanket'],
            correctIndex: 0,
            explanation: 'A magnifier makes tiny things look bigger!',
          ),
          ChoiceQuestion(
            badge: 'Opposites',
            prompt: 'What is the opposite of GENEROUS?',
            visualHeader: '🎁  GENEROUS',
            options: ['Selfish', 'Friendly', 'Clever', 'Bright'],
            correctIndex: 0,
            explanation: 'Generous means sharing freely; Selfish is the opposite.',
          ),
        ];

      case AgeBand.champion:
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
            badge: 'Vocab Boost',
            prompt: 'Someone who is RESILIENT can...',
            visualHeader: '🌱  RESILIENT',
            options: [
              'Bounce back from setbacks',
              'Never make mistakes',
              'Speak five languages',
              'Run without resting',
            ],
            correctIndex: 0,
            explanation: 'Resilient means recovering quickly from challenges!',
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
            badge: 'Synonym Sprint',
            prompt: 'Which word is closest in meaning to METICULOUS?',
            visualHeader: '🎯  METICULOUS',
            options: ['Very careful & detailed', 'Extremely loud', 'Always in a hurry', 'Easily bored'],
            correctIndex: 0,
            explanation: 'Meticulous means paying great attention to detail.',
          ),
          ChoiceQuestion(
            badge: 'Precision Word',
            prompt: 'The mountain trail was ___, winding steeply up the cliffs.',
            visualHeader: '⛰️  Fill the blank',
            options: ['treacherous', 'delicious', 'musical', 'transparent'],
            correctIndex: 0,
            explanation: 'Treacherous means hazardous or full of hidden dangers.',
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

  static List<_ScrambleSeed> _scramblesFor(AgeBand band) {
    switch (band) {
      case AgeBand.explorer:
        return const [
          _ScrambleSeed(word: 'STAR', emoji: '⭐', hint: 'Shines in the night sky'),
          _ScrambleSeed(word: 'FISH', emoji: '🐟', hint: 'Swims in the water'),
          _ScrambleSeed(word: 'CAKE', emoji: '🎂', hint: 'Yummy birthday treat'),
          _ScrambleSeed(word: 'MOON', emoji: '🌙', hint: 'Glows above at bedtime'),
          _ScrambleSeed(word: 'DUCK', emoji: '🦆', hint: 'Says quack at the pond'),
          _ScrambleSeed(word: 'BEAR', emoji: '🐻', hint: 'Furry forest animal'),
        ];
      case AgeBand.adventurer:
        return const [
          _ScrambleSeed(word: 'PLANET', emoji: '🪐', hint: 'Orbits around a star'),
          _ScrambleSeed(word: 'ROCKET', emoji: '🚀', hint: 'Blasts into outer space'),
          _ScrambleSeed(word: 'JUNGLE', emoji: '🌴', hint: 'Thick tropical forest'),
          _ScrambleSeed(word: 'PUZZLE', emoji: '🧩', hint: 'Pieces fit together'),
          _ScrambleSeed(word: 'CASTLE', emoji: '🏰', hint: 'Home for kings and queens'),
          _ScrambleSeed(word: 'PIRATE', emoji: '🏴‍☠️', hint: 'Sails searching for treasure'),
        ];
      case AgeBand.champion:
        return const [
          _ScrambleSeed(word: 'GALAXY', emoji: '🌌', hint: 'Billions of stars together'),
          _ScrambleSeed(word: 'COMPASS', emoji: '🧭', hint: 'Points toward magnetic north'),
          _ScrambleSeed(word: 'VOLCANO', emoji: '🌋', hint: 'Mountain that erupts lava'),
          _ScrambleSeed(word: 'MYSTERY', emoji: '🕵️', hint: 'A secret waiting to be solved'),
          _ScrambleSeed(word: 'GRAVITY', emoji: '🍎', hint: 'Force that keeps planets in orbit'),
          _ScrambleSeed(word: 'CRYSTAL', emoji: '💎', hint: 'Sparkling geometric mineral'),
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
    required AgeBand ageBand,
    required int skillLevel,
    int rounds = 5,
    Random? random,
  }) {
    final rng = random ?? Random();
    final levelBoost = ((skillLevel - 1) ~/ 3).clamp(0, 2);
    final result = <MemoryRound>[];

    for (var i = 0; i < rounds; i++) {
      int gridSize;
      int tiles;
      int previewMs;

      switch (ageBand) {
        case AgeBand.explorer:
          gridSize = 3;
          tiles = (3 + (i ~/ 2) + (levelBoost > 0 ? 1 : 0)).clamp(3, 5);
          previewMs = 2600 - (i * 120);
        case AgeBand.adventurer:
          gridSize = i < 2 ? 3 : 4;
          tiles = (4 + (i ~/ 2) + levelBoost).clamp(4, gridSize == 3 ? 5 : 7);
          previewMs = 2150 - (i * 100);
        case AgeBand.champion:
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
          previewMillis: previewMs.clamp(1200, 2800),
          roundLabel: 'Pattern ${i + 1} of $rounds • $tiles glowing tiles',
        ),
      );
    }
    return result;
  }
}

class LogicEngine {
  static List<ChoiceQuestion> generateSession({
    required AgeBand ageBand,
    required int skillLevel,
    int count = 7,
    Random? random,
  }) {
    final rng = random ?? Random();
    final pool = <ChoiceQuestion>[
      ..._generateNumberSequences(ageBand, skillLevel, rng),
      ..._generateShapePatterns(ageBand, rng),
      ..._oddOneOutFor(ageBand),
    ]..shuffle(rng);

    return pool.take(count).map((q) {
      final correct = q.options[q.correctIndex];
      final shuffled = List<String>.from(q.options)..shuffle(rng);
      return ChoiceQuestion(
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
    AgeBand band,
    int level,
    Random rng,
  ) {
    final list = <ChoiceQuestion>[];
    if (band == AgeBand.explorer) {
      for (final step in [1, 2]) {
        final start = 1 + rng.nextInt(5);
        final seq = List.generate(4, (i) => start + i * step);
        final ans = start + 4 * step;
        list.add(_seqChoice(seq, ans, 'Each number adds +$step!', rng));
      }
    } else if (band == AgeBand.adventurer) {
      for (final step in [3, 5, 4]) {
        final start = 2 + rng.nextInt(10);
        final seq = List.generate(4, (i) => start + i * step);
        final ans = start + 4 * step;
        list.add(_seqChoice(seq, ans, 'Add +$step each time!', rng));
      }
      // Doubling pattern
      final start = 2 + rng.nextInt(2);
      final seq = [start, start * 2, start * 4, start * 8];
      list.add(_seqChoice(seq, start * 16, 'Each number doubles (×2)!', rng));
    } else {
      // Growing difference: +2, +4, +6, +8
      final start = 2 + rng.nextInt(5);
      final seq = [start, start + 2, start + 6, start + 12];
      final ans = start + 20;
      list.add(_seqChoice(seq, ans, 'Differences grow: +2, +4, +6, +8!', rng));

      // Squares
      list.add(_seqChoice(const [1, 4, 9, 16], 25, 'Square numbers: 1², 2², 3², 4², 5²!', rng));

      // Fibonacci-like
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
    for (final delta in [-4, -2, -1, 1, 2, 3, 5]) {
      if (set.length >= 4) break;
      if (answer + delta > 0) set.add(answer + delta);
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
    AgeBand band,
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

      if (band == AgeBand.explorer) {
        // ABAB?
        seq = '$a  $b  $a  $b  ?';
        answer = a;
        explain = 'The pattern alternates $a then $b!';
      } else if (band == AgeBand.adventurer) {
        // ABCAB?
        seq = '$a  $b  $c  $a  $b  ?';
        answer = c;
        explain = 'The repeating trio is $a $b $c!';
      } else {
        // A B B C A B B ?
        seq = '$a  $b  $b  $c  $a  $b  $b  ?';
        answer = c;
        explain = 'Every cycle goes $a, two $b, then $c!';
      }

      out.add(
        ChoiceQuestion(
          badge: 'Pattern Detective',
          prompt: 'Which symbol completes the pattern?',
          visualHeader: seq,
          options: symbols,
          correctIndex: symbols.indexOf(answer),
          explanation: explain,
        ),
      );
    }
    return out;
  }

  static List<ChoiceQuestion> _oddOneOutFor(AgeBand band) {
    switch (band) {
      case AgeBand.explorer:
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
          ChoiceQuestion(
            badge: 'Odd One Out',
            prompt: 'Which one does NOT belong?',
            visualHeader: '🔎  Spot the different one',
            options: ['🎸 Guitar', '🔴 Red', '🔵 Blue', '🟢 Green'],
            correctIndex: 0,
            explanation: 'Guitar is an instrument; the others are colors!',
          ),
        ];

      case AgeBand.adventurer:
        return const [
          ChoiceQuestion(
            badge: 'Odd One Out',
            prompt: 'Three belong together. Which one is different?',
            visualHeader: '🧩  Logic Sort',
            options: ['🌊 Ocean', '🪐 Saturn', '🔴 Mars', '🌍 Earth'],
            correctIndex: 0,
            explanation: 'Saturn, Mars, and Earth are planets; Ocean is water on Earth!',
          ),
          ChoiceQuestion(
            badge: 'Odd One Out',
            prompt: 'Which one does NOT belong with the others?',
            visualHeader: '🧩  Logic Sort',
            options: ['🕷️ Spider', '🦅 Eagle', '🐧 Penguin', '🦉 Owl'],
            correctIndex: 0,
            explanation: 'Eagle, Penguin, and Owl are birds; a Spider is an arachnid!',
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

      case AgeBand.champion:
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
            badge: 'Odd One Out',
            prompt: 'Which animal does NOT belong?',
            visualHeader: '🧬  Science Logic',
            options: ['🐬 Dolphin', '🦈 Shark', '🐟 Salmon', '🐡 Pufferfish'],
            correctIndex: 0,
            explanation: 'Dolphins are mammals; the other three are fish!',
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
