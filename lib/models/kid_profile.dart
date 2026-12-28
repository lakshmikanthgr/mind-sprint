import 'package:material_ui/material_ui.dart';
import 'skill_type.dart';

/// Four progressive mastery tiers that each skill moves through independently.
enum SkillTier {
  sprout, // Level 1 (skillLevels 1-2)
  explorer, // Level 2 (skillLevels 3-4)
  adventurer, // Level 3 (skillLevels 5-7)
  champion, // Level 4 (skillLevels 8-10)
}

extension SkillTierMeta on SkillTier {
  int get tierNumber => switch (this) {
        SkillTier.sprout => 1,
        SkillTier.explorer => 2,
        SkillTier.adventurer => 3,
        SkillTier.champion => 4,
      };

  String get levelLabel => 'Level $tierNumber';

  String get emoji => switch (this) {
        SkillTier.sprout => '🌱',
        SkillTier.explorer => '🧭',
        SkillTier.adventurer => '🚀',
        SkillTier.champion => '🏆',
      };

  String get title => switch (this) {
        SkillTier.sprout => 'Sprout',
        SkillTier.explorer => 'Explorer',
        SkillTier.adventurer => 'Adventurer',
        SkillTier.champion => 'Champion',
      };

  String get badgeLabel => 'Level $tierNumber • $title';

  String get shortLabel => '$emoji L$tierNumber $title';

  String get description => switch (this) {
        SkillTier.sprout =>
          'First steps — ABCs, animal sounds, counting 1–5, 2×2 memory & bright patterns',
        SkillTier.explorer =>
          'Early readers — phonics, visual sums, 3×3 memory & shape patterns',
        SkillTier.adventurer =>
          'Growing thinkers — grammar, times tables, 4×4 memory & number logic',
        SkillTier.champion =>
          'Master challenges — roots, inference, algebra, 5×5 memory & tricky sequences',
      };

  /// Starting per-skill level (1..10) when a kid starts in this tier.
  int get startingSkillLevel => switch (this) {
        SkillTier.sprout => 1,
        SkillTier.explorer => 3,
        SkillTier.adventurer => 5,
        SkillTier.champion => 8,
      };

  int get startingSkillScore => switch (this) {
        SkillTier.sprout => 160,
        SkillTier.explorer => 250,
        SkillTier.adventurer => 360,
        SkillTier.champion => 500,
      };

  static SkillTier fromSkillLevel(int level) {
    if (level <= 2) return SkillTier.sprout;
    if (level <= 4) return SkillTier.explorer;
    if (level <= 7) return SkillTier.adventurer;
    return SkillTier.champion;
  }

  static SkillTier fromName(String name) {
    return SkillTier.values.firstWhere(
      (t) => t.name == name,
      orElse: () => SkillTier.explorer,
    );
  }

  /// Backward-compatibility helper for legacy profiles saved with an `age` field.
  static SkillTier fromLegacyAge(int age) {
    if (age <= 4) return SkillTier.sprout;
    if (age <= 6) return SkillTier.explorer;
    if (age <= 9) return SkillTier.adventurer;
    return SkillTier.champion;
  }
}

class KidAvatar {
  final String id;
  final String emoji;
  final String label;
  final Color color;

  const KidAvatar({
    required this.id,
    required this.emoji,
    required this.label,
    required this.color,
  });

  static const List<KidAvatar> all = [
    KidAvatar(id: 'fox', emoji: '🦊', label: 'Fox', color: Color(0xFFFF8A5B)),
    KidAvatar(id: 'owl', emoji: '🦉', label: 'Owl', color: Color(0xFF6366F1)),
    KidAvatar(id: 'panda', emoji: '🐼', label: 'Panda', color: Color(0xFF10B981)),
    KidAvatar(id: 'dino', emoji: '🦖', label: 'Dino', color: Color(0xFF22C55E)),
    KidAvatar(id: 'unicorn', emoji: '🦄', label: 'Unicorn', color: Color(0xFFEC4899)),
    KidAvatar(id: 'astro', emoji: '🧑‍🚀', label: 'Astro', color: Color(0xFF0EA5E9)),
    KidAvatar(id: 'lion', emoji: '🦁', label: 'Lion', color: Color(0xFFF59E0B)),
    KidAvatar(id: 'octopus', emoji: '🐙', label: 'Octo', color: Color(0xFF8B5CF6)),
  ];

  static KidAvatar byId(String id) {
    return all.firstWhere((a) => a.id == id, orElse: () => all.first);
  }
}

class BadgeDefinition {
  final String id;
  final String title;
  final String description;
  final String emoji;
  final Color color;

  const BadgeDefinition({
    required this.id,
    required this.title,
    required this.description,
    required this.emoji,
    required this.color,
  });

  static const List<BadgeDefinition> all = [
    BadgeDefinition(
      id: 'first_sprint',
      title: 'First Spark',
      description: 'Complete your very first brain game.',
      emoji: '⚡',
      color: Color(0xFFFFB703),
    ),
    BadgeDefinition(
      id: 'daily_champion',
      title: 'Daily Champion',
      description: 'Finish all 3 games in a Daily Sprint.',
      emoji: '🏆',
      color: Color(0xFF4F46E5),
    ),
    BadgeDefinition(
      id: 'perfect_round',
      title: 'Bullseye!',
      description: 'Score 100% accuracy in any game.',
      emoji: '🎯',
      color: Color(0xFFEF4444),
    ),
    BadgeDefinition(
      id: 'streak_3',
      title: '3-Day Streak',
      description: 'Train your brain 3 days in a row.',
      emoji: '🔥',
      color: Color(0xFFFF6B35),
    ),
    BadgeDefinition(
      id: 'math_whiz',
      title: 'Rocket Pilot',
      description: 'Reach Explorer Tier (Lv 3+) in Rocket Math.',
      emoji: '🚀',
      color: Color(0xFFFF6B6B),
    ),
    BadgeDefinition(
      id: 'word_wizard',
      title: 'Word Wizard',
      description: 'Reach Explorer Tier (Lv 3+) in Word Spark.',
      emoji: '📖',
      color: Color(0xFF0EA5E9),
    ),
    BadgeDefinition(
      id: 'memory_master',
      title: 'Memory Ace',
      description: 'Reach Explorer Tier (Lv 3+) in Memory Matrix.',
      emoji: '🧠',
      color: Color(0xFF8B5CF6),
    ),
    BadgeDefinition(
      id: 'logic_legend',
      title: 'Puzzle Pro',
      description: 'Reach Explorer Tier (Lv 3+) in Pattern Lab.',
      emoji: '🧩',
      color: Color(0xFF10B981),
    ),
    BadgeDefinition(
      id: 'english_star',
      title: 'English Star',
      description: 'Complete 3 English Lessons.',
      emoji: '📚',
      color: Color(0xFF0284C7),
    ),
  ];

  static BadgeDefinition byId(String id) {
    return all.firstWhere((b) => b.id == id, orElse: () => all.first);
  }
}

class GameSessionRecord {
  final String id;
  final SkillType skill;
  final int score;
  final int correctCount;
  final int totalQuestions;
  final int xpEarned;
  final int durationSeconds;
  final DateTime playedAt;

  const GameSessionRecord({
    required this.id,
    required this.skill,
    required this.score,
    required this.correctCount,
    required this.totalQuestions,
    required this.xpEarned,
    required this.durationSeconds,
    required this.playedAt,
  });

  double get accuracy =>
      totalQuestions == 0 ? 0 : (correctCount / totalQuestions).clamp(0.0, 1.0);

  int get stars {
    if (accuracy >= 0.9) return 3;
    if (accuracy >= 0.65) return 2;
    return 1;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'skill': skill.id,
        'score': score,
        'correctCount': correctCount,
        'totalQuestions': totalQuestions,
        'xpEarned': xpEarned,
        'durationSeconds': durationSeconds,
        'playedAt': playedAt.toIso8601String(),
      };

  factory GameSessionRecord.fromJson(Map<String, dynamic> json) {
    return GameSessionRecord(
      id: json['id'] as String? ?? '',
      skill: SkillTypeMeta.fromId(json['skill'] as String? ?? 'math'),
      score: json['score'] as int? ?? 0,
      correctCount: json['correctCount'] as int? ?? 0,
      totalQuestions: json['totalQuestions'] as int? ?? 1,
      xpEarned: json['xpEarned'] as int? ?? 0,
      durationSeconds: json['durationSeconds'] as int? ?? 30,
      playedAt: DateTime.tryParse(json['playedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

class KidProfile {
  final String id;
  final String name;
  final SkillTier startingTier;
  final String avatarId;
  final int xp;
  final int streakDays;
  final String? lastPlayedDateKey; // YYYY-MM-DD
  final List<String> activeDateKeys;
  final Map<SkillType, int> skillScores; // 100..1000
  final Map<SkillType, int> skillLevels; // 1..10 (drives per-skill SkillTier!)
  final Map<SkillType, int> bestGameScores;
  final List<String> unlockedBadges;
  final Map<String, int> completedLessons; // lessonId -> best stars (1..3)
  final String? dailySprintDateKey;
  final List<SkillType> completedDailySkills;
  final List<GameSessionRecord> recentSessions;

  const KidProfile({
    required this.id,
    required this.name,
    required this.startingTier,
    required this.avatarId,
    this.xp = 0,
    this.streakDays = 0,
    this.lastPlayedDateKey,
    this.activeDateKeys = const [],
    required this.skillScores,
    required this.skillLevels,
    required this.bestGameScores,
    this.unlockedBadges = const [],
    this.completedLessons = const {},
    this.dailySprintDateKey,
    this.completedDailySkills = const [],
    this.recentSessions = const [],
  });

  factory KidProfile.create({
    required String id,
    required String name,
    required SkillTier startingTier,
    required String avatarId,
  }) {
    return KidProfile(
      id: id,
      name: name,
      startingTier: startingTier,
      avatarId: avatarId,
      skillScores: {
        for (final s in SkillType.values) s: startingTier.startingSkillScore,
      },
      skillLevels: {
        for (final s in SkillType.values) s: startingTier.startingSkillLevel,
      },
      bestGameScores: {
        for (final s in SkillType.values) s: 0,
      },
    );
  }

  /// Each skill has its own independent mastery tier derived from its skillLevel (1..10).
  SkillTier tierForSkill(SkillType skill) {
    final lv = skillLevels[skill] ?? startingTier.startingSkillLevel;
    return SkillTierMeta.fromSkillLevel(lv);
  }

  /// Current Reading / English tier (used for English Lessons spotlight & filtering).
  SkillTier get englishTier => tierForSkill(SkillType.reading);

  /// Overall summary tier based on average skill level across all 4 skills.
  SkillTier get overallTier {
    if (skillLevels.isEmpty) return startingTier;
    final avg = skillLevels.values.fold<int>(0, (a, b) => a + b) /
        skillLevels.length;
    return SkillTierMeta.fromSkillLevel(avg.round());
  }

  KidAvatar get avatar => KidAvatar.byId(avatarId);

  int get level => (xp ~/ 250) + 1;
  int get xpIntoCurrentLevel => xp % 250;
  double get levelProgress => xpIntoCurrentLevel / 250.0;

  /// Elevate-style overall MindSprint Score (average of all 4 skill scores, 100..1000).
  int get sprintScore {
    if (skillScores.isEmpty) return 200;
    final sum = skillScores.values.fold<int>(0, (a, b) => a + b);
    return (sum / skillScores.length).round();
  }

  int get totalGamesPlayed => recentSessions.length;

  double get averageAccuracy {
    if (recentSessions.isEmpty) return 0;
    final total = recentSessions.fold<double>(0, (a, s) => a + s.accuracy);
    return total / recentSessions.length;
  }

  double accuracyForSkill(SkillType skill) {
    final list = recentSessions.where((s) => s.skill == skill).toList();
    if (list.isEmpty) return 0;
    final total = list.fold<double>(0, (a, s) => a + s.accuracy);
    return total / list.length;
  }

  KidProfile copyWith({
    String? name,
    SkillTier? startingTier,
    String? avatarId,
    int? xp,
    int? streakDays,
    String? lastPlayedDateKey,
    List<String>? activeDateKeys,
    Map<SkillType, int>? skillScores,
    Map<SkillType, int>? skillLevels,
    Map<SkillType, int>? bestGameScores,
    List<String>? unlockedBadges,
    Map<String, int>? completedLessons,
    String? dailySprintDateKey,
    List<SkillType>? completedDailySkills,
    List<GameSessionRecord>? recentSessions,
  }) {
    return KidProfile(
      id: id,
      name: name ?? this.name,
      startingTier: startingTier ?? this.startingTier,
      avatarId: avatarId ?? this.avatarId,
      xp: xp ?? this.xp,
      streakDays: streakDays ?? this.streakDays,
      lastPlayedDateKey: lastPlayedDateKey ?? this.lastPlayedDateKey,
      activeDateKeys: activeDateKeys ?? this.activeDateKeys,
      skillScores: skillScores ?? this.skillScores,
      skillLevels: skillLevels ?? this.skillLevels,
      bestGameScores: bestGameScores ?? this.bestGameScores,
      unlockedBadges: unlockedBadges ?? this.unlockedBadges,
      completedLessons: completedLessons ?? this.completedLessons,
      dailySprintDateKey: dailySprintDateKey ?? this.dailySprintDateKey,
      completedDailySkills: completedDailySkills ?? this.completedDailySkills,
      recentSessions: recentSessions ?? this.recentSessions,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'startingTier': startingTier.name,
        'avatarId': avatarId,
        'xp': xp,
        'streakDays': streakDays,
        'lastPlayedDateKey': lastPlayedDateKey,
        'activeDateKeys': activeDateKeys,
        'skillScores': {
          for (final e in skillScores.entries) e.key.id: e.value,
        },
        'skillLevels': {
          for (final e in skillLevels.entries) e.key.id: e.value,
        },
        'bestGameScores': {
          for (final e in bestGameScores.entries) e.key.id: e.value,
        },
        'unlockedBadges': unlockedBadges,
        'completedLessons': completedLessons,
        'dailySprintDateKey': dailySprintDateKey,
        'completedDailySkills': completedDailySkills.map((s) => s.id).toList(),
        'recentSessions': recentSessions.map((r) => r.toJson()).toList(),
      };

  factory KidProfile.fromJson(Map<String, dynamic> json) {
    // Seamless migration from legacy `age` profiles to `startingTier`
    final SkillTier tier;
    if (json['startingTier'] is String) {
      tier = SkillTierMeta.fromName(json['startingTier'] as String);
    } else if (json['age'] is int) {
      tier = SkillTierMeta.fromLegacyAge(json['age'] as int);
    } else {
      tier = SkillTier.explorer;
    }

    Map<SkillType, int> parseSkillMap(dynamic raw, int fallback) {
      final result = {for (final s in SkillType.values) s: fallback};
      if (raw is Map) {
        for (final entry in raw.entries) {
          final skill = SkillTypeMeta.fromId(entry.key.toString());
          if (entry.value is int) {
            result[skill] = entry.value as int;
          }
        }
      }
      return result;
    }

    final parsedLessons = <String, int>{};
    if (json['completedLessons'] is Map) {
      for (final entry in (json['completedLessons'] as Map).entries) {
        if (entry.value is int) {
          parsedLessons[entry.key.toString()] = entry.value as int;
        }
      }
    }

    // Migrate legacy skillLevels that were all 1 under an older age-based profile
    final rawLevels = parseSkillMap(json['skillLevels'], tier.startingSkillLevel);
    final isLegacyAgeProfile =
        json['startingTier'] == null && json['age'] is int;
    final migratedLevels = isLegacyAgeProfile
        ? {
            for (final e in rawLevels.entries)
              e.key: (e.value < tier.startingSkillLevel
                      ? tier.startingSkillLevel
                      : e.value)
                  .clamp(1, 10),
          }
        : rawLevels;

    return KidProfile(
      id: json['id'] as String? ?? 'kid_1',
      name: json['name'] as String? ?? 'Explorer',
      startingTier: tier,
      avatarId: json['avatarId'] as String? ?? 'fox',
      xp: json['xp'] as int? ?? 0,
      streakDays: json['streakDays'] as int? ?? 0,
      lastPlayedDateKey: json['lastPlayedDateKey'] as String?,
      activeDateKeys: (json['activeDateKeys'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      skillScores: parseSkillMap(json['skillScores'], tier.startingSkillScore),
      skillLevels: migratedLevels,
      bestGameScores: parseSkillMap(json['bestGameScores'], 0),
      unlockedBadges: (json['unlockedBadges'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      completedLessons: parsedLessons,
      dailySprintDateKey: json['dailySprintDateKey'] as String?,
      completedDailySkills: (json['completedDailySkills'] as List<dynamic>?)
              ?.map((e) => SkillTypeMeta.fromId(e.toString()))
              .toList() ??
          const [],
      recentSessions: (json['recentSessions'] as List<dynamic>?)
              ?.whereType<Map<String, dynamic>>()
              .map(GameSessionRecord.fromJson)
              .toList() ??
          const [],
    );
  }
}
