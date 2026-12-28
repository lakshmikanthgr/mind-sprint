import 'package:material_ui/material_ui.dart';
import 'skill_type.dart';

enum AgeBand {
  sprout, // 3-4
  explorer, // 5-6
  adventurer, // 7-9
  champion, // 10-12
}

extension AgeBandMeta on AgeBand {
  String get title => switch (this) {
        AgeBand.sprout => 'Little Sprout',
        AgeBand.explorer => 'Explorer',
        AgeBand.adventurer => 'Adventurer',
        AgeBand.champion => 'Champion',
      };

  String get ageRange => switch (this) {
        AgeBand.sprout => 'Ages 3–4',
        AgeBand.explorer => 'Ages 5–6',
        AgeBand.adventurer => 'Ages 7–9',
        AgeBand.champion => 'Ages 10–12',
      };

  String get description => switch (this) {
        AgeBand.sprout =>
          'ABCs, animal sounds, counting 1–5, 2×2 memory & color patterns',
        AgeBand.explorer =>
          'Phonics & sight words, visual sums, 3×3 memory & shape patterns',
        AgeBand.adventurer =>
          'Grammar, reading & vocab, mental math, 4×4 memory & number logic',
        AgeBand.champion =>
          'Advanced vocab & inference, speed math, 5×5 memory & tricky sequences',
      };

  static AgeBand fromAge(int age) {
    if (age <= 4) return AgeBand.sprout;
    if (age <= 6) return AgeBand.explorer;
    if (age <= 9) return AgeBand.adventurer;
    return AgeBand.champion;
  }

  static AgeBand fromName(String name) {
    return AgeBand.values.firstWhere(
      (b) => b.name == name,
      orElse: () => AgeBand.explorer,
    );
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
      description: 'Reach Level 3 in Rocket Math.',
      emoji: '🚀',
      color: Color(0xFFFF6B6B),
    ),
    BadgeDefinition(
      id: 'word_wizard',
      title: 'Word Wizard',
      description: 'Reach Level 3 in Word Spark.',
      emoji: '📖',
      color: Color(0xFF0EA5E9),
    ),
    BadgeDefinition(
      id: 'memory_master',
      title: 'Memory Ace',
      description: 'Reach Level 3 in Memory Matrix.',
      emoji: '🧠',
      color: Color(0xFF8B5CF6),
    ),
    BadgeDefinition(
      id: 'logic_legend',
      title: 'Puzzle Pro',
      description: 'Reach Level 3 in Pattern Lab.',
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
  final int age;
  final String avatarId;
  final int xp;
  final int streakDays;
  final String? lastPlayedDateKey; // YYYY-MM-DD
  final List<String> activeDateKeys;
  final Map<SkillType, int> skillScores; // 100..1000
  final Map<SkillType, int> skillLevels; // 1..10
  final Map<SkillType, int> bestGameScores;
  final List<String> unlockedBadges;
  final Map<String, int> completedLessons; // lessonId -> best stars (1..3)
  final String? dailySprintDateKey;
  final List<SkillType> completedDailySkills;
  final List<GameSessionRecord> recentSessions;

  const KidProfile({
    required this.id,
    required this.name,
    required this.age,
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
    required int age,
    required String avatarId,
  }) {
    final baseScore = switch (AgeBandMeta.fromAge(age)) {
      AgeBand.sprout => 160,
      AgeBand.explorer => 200,
      AgeBand.adventurer => 250,
      AgeBand.champion => 300,
    };
    return KidProfile(
      id: id,
      name: name,
      age: age,
      avatarId: avatarId,
      skillScores: {
        for (final s in SkillType.values) s: baseScore,
      },
      skillLevels: {
        for (final s in SkillType.values) s: 1,
      },
      bestGameScores: {
        for (final s in SkillType.values) s: 0,
      },
    );
  }

  AgeBand get ageBand => AgeBandMeta.fromAge(age);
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
    int? age,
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
      age: age ?? this.age,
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
        'age': age,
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

    return KidProfile(
      id: json['id'] as String? ?? 'kid_1',
      name: json['name'] as String? ?? 'Explorer',
      age: (json['age'] as int? ?? 8).clamp(3, 12),
      avatarId: json['avatarId'] as String? ?? 'fox',
      xp: json['xp'] as int? ?? 0,
      streakDays: json['streakDays'] as int? ?? 0,
      lastPlayedDateKey: json['lastPlayedDateKey'] as String?,
      activeDateKeys: (json['activeDateKeys'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      skillScores: parseSkillMap(json['skillScores'], 250),
      skillLevels: parseSkillMap(json['skillLevels'], 1),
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
