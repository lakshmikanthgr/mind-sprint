import 'package:flutter/foundation.dart';
import '../models/english_lesson.dart';
import '../models/kid_profile.dart';
import '../models/skill_type.dart';
import 'content_database.dart';
import 'storage_service.dart';

class SessionOutcome {
  final GameSessionRecord record;
  final int scoreDelta;
  final int previousSkillScore;
  final int newSkillScore;
  final bool leveledUpSkill;
  final SkillTier? promotedToTier;
  final bool leveledUpOverall;
  final bool completedDailySprintNow;
  final List<BadgeDefinition> newBadges;
  final bool isNewPersonalBest;

  const SessionOutcome({
    required this.record,
    required this.scoreDelta,
    required this.previousSkillScore,
    required this.newSkillScore,
    required this.leveledUpSkill,
    this.promotedToTier,
    required this.leveledUpOverall,
    required this.completedDailySprintNow,
    required this.newBadges,
    required this.isNewPersonalBest,
  });
}

class AppState extends ChangeNotifier {
  final StorageService _storage;
  final ContentDatabase contentDb;

  List<KidProfile> _profiles = [];
  List<EnglishLesson> _englishLessons = const [];
  String? _activeProfileId;
  bool _isLoaded = false;

  AppState({
    StorageService? storage,
    ContentDatabase? contentDb,
  })  : _storage = storage ?? StorageService(),
        contentDb = contentDb ?? ContentDatabase();

  bool get isLoaded => _isLoaded;
  List<KidProfile> get profiles => List.unmodifiable(_profiles);
  List<EnglishLesson> get allEnglishLessons => _englishLessons;

  List<EnglishLesson> englishLessonsFor(SkillTier? tier) {
    if (tier == null) return _englishLessons;
    return _englishLessons.where((l) => l.tier == tier).toList();
  }

  KidProfile? get activeProfile {
    if (_profiles.isEmpty) return null;
    if (_activeProfileId == null) return _profiles.first;
    return _profiles.firstWhere(
      (p) => p.id == _activeProfileId,
      orElse: () => _profiles.first,
    );
  }

  Future<void> init() async {
    final data = await _storage.load();
    try {
      await contentDb.init();
      _englishLessons = await contentDb.getEnglishLessons();
    } catch (_) {
      // Safe fallback if assets/SQLite fail to initialize
    }
    _profiles = data.profiles;
    _activeProfileId = data.activeProfileId ??
        (_profiles.isNotEmpty ? _profiles.first.id : null);
    _isLoaded = true;
    notifyListeners();
  }

  String todayDateKey([DateTime? now]) {
    final d = now ?? DateTime.now();
    final mm = d.month.toString().padLeft(2, '0');
    final dd = d.day.toString().padLeft(2, '0');
    return '${d.year}-$mm-$dd';
  }

  /// Deterministically picks 3 of the 4 skills for today's Daily Sprint.
  List<SkillType> dailySprintSkillsFor(KidProfile profile, [DateTime? now]) {
    final d = now ?? DateTime.now();
    final dayNumber = d.year * 372 + d.month * 31 + d.day;
    final profileOffset = profile.id.codeUnits.fold<int>(0, (a, b) => a + b);
    final skipIndex = (dayNumber + profileOffset) % SkillType.values.length;
    final skills = <SkillType>[];
    for (var i = 0; i < SkillType.values.length; i++) {
      final idx = (skipIndex + 1 + i) % SkillType.values.length;
      if (skills.length < 3) {
        skills.add(SkillType.values[idx]);
      }
    }
    return skills;
  }

  List<SkillType> completedDailySkillsToday(KidProfile profile) {
    final today = todayDateKey();
    if (profile.dailySprintDateKey != today) return const [];
    return profile.completedDailySkills;
  }

  bool isDailySprintComplete(KidProfile profile) {
    final target = dailySprintSkillsFor(profile);
    final done = completedDailySkillsToday(profile);
    return target.every(done.contains);
  }

  SkillType? nextDailySprintSkill(KidProfile profile) {
    final target = dailySprintSkillsFor(profile);
    final done = completedDailySkillsToday(profile);
    for (final s in target) {
      if (!done.contains(s)) return s;
    }
    return null;
  }

  Future<KidProfile> addProfile({
    required String name,
    required SkillTier startingTier,
    required String avatarId,
  }) async {
    final id = 'kid_${DateTime.now().microsecondsSinceEpoch}';
    final profile = KidProfile.create(
      id: id,
      name: name.trim(),
      startingTier: startingTier,
      avatarId: avatarId,
    );
    _profiles = [..._profiles, profile];
    _activeProfileId = profile.id;
    notifyListeners();
    await _persist();
    return profile;
  }

  Future<void> switchProfile(String profileId) async {
    if (_profiles.any((p) => p.id == profileId)) {
      _activeProfileId = profileId;
      notifyListeners();
      await _persist();
    }
  }

  Future<void> updateProfile({
    required String profileId,
    String? name,
    SkillTier? startingTier,
    String? avatarId,
    bool applyTierToAllSkills = false,
  }) async {
    _profiles = _profiles.map((p) {
      if (p.id != profileId) return p;
      final nextTier = startingTier ?? p.startingTier;
      final nextLevels = applyTierToAllSkills
          ? {for (final s in SkillType.values) s: nextTier.startingSkillLevel}
          : p.skillLevels;
      return p.copyWith(
        name: name?.trim().isNotEmpty == true ? name!.trim() : p.name,
        startingTier: nextTier,
        avatarId: avatarId ?? p.avatarId,
        skillLevels: nextLevels,
      );
    }).toList();
    notifyListeners();
    await _persist();
  }

  /// Allows parents to tune an individual skill's tier independently (Option B).
  Future<void> setSkillTier({
    required String profileId,
    required SkillType skill,
    required SkillTier tier,
  }) async {
    _profiles = _profiles.map((p) {
      if (p.id != profileId) return p;
      final updatedLevels = Map<SkillType, int>.from(p.skillLevels)
        ..[skill] = tier.startingSkillLevel;
      return p.copyWith(skillLevels: updatedLevels);
    }).toList();
    notifyListeners();
    await _persist();
  }

  Future<void> deleteProfile(String profileId) async {
    _profiles = _profiles.where((p) => p.id != profileId).toList();
    if (_activeProfileId == profileId) {
      _activeProfileId = _profiles.isNotEmpty ? _profiles.first.id : null;
    }
    notifyListeners();
    await _persist();
  }

  Future<void> resetProfileProgress(String profileId) async {
    _profiles = _profiles.map((p) {
      if (p.id != profileId) return p;
      return KidProfile.create(
        id: p.id,
        name: p.name,
        startingTier: p.startingTier,
        avatarId: p.avatarId,
      );
    }).toList();
    notifyListeners();
    await _persist();
  }

  Future<SessionOutcome> recordGameSession({
    required SkillType skill,
    required int score,
    required int correctCount,
    required int totalQuestions,
    required int durationSeconds,
    String? lessonId,
    Iterable<String> seenQuestionIds = const [],
  }) async {
    final profile = activeProfile!;
    final now = DateTime.now();
    final todayKey = todayDateKey(now);
    final yesterdayKey = todayDateKey(now.subtract(const Duration(days: 1)));

    final accuracy =
        totalQuestions == 0 ? 0.0 : (correctCount / totalQuestions).clamp(0.0, 1.0);

    // XP calculation
    var xpEarned = 35 + (accuracy * 65).round() + (score ~/ 25);

    // Skill score adjustment (Elevate-style 100..1000)
    final prevSkillScore = profile.skillScores[skill] ?? 250;
    int scoreDelta;
    if (accuracy >= 0.9) {
      scoreDelta = 24;
    } else if (accuracy >= 0.75) {
      scoreDelta = 16;
    } else if (accuracy >= 0.5) {
      scoreDelta = 8;
    } else {
      scoreDelta = 3; // Kids always feel rewarded for trying!
    }
    final newSkillScore = (prevSkillScore + scoreDelta).clamp(100, 1000);

    // Independent per-skill mastery level (1..10) -> drives per-skill SkillTier!
    final prevSkillLevel = profile.skillLevels[skill] ?? 1;
    final prevTier = SkillTierMeta.fromSkillLevel(prevSkillLevel);
    var newSkillLevel = prevSkillLevel;
    if (accuracy >= 0.8 && prevSkillLevel < 10) {
      newSkillLevel = prevSkillLevel + 1;
    } else if (accuracy < 0.4 && prevSkillLevel > 1) {
      newSkillLevel = prevSkillLevel - 1;
    }
    final newTier = SkillTierMeta.fromSkillLevel(newSkillLevel);
    final promotedToTier = newTier.index > prevTier.index ? newTier : null;

    // Streak update
    var newStreak = profile.streakDays;
    if (profile.lastPlayedDateKey == null) {
      newStreak = 1;
    } else if (profile.lastPlayedDateKey == todayKey) {
      newStreak = profile.streakDays == 0 ? 1 : profile.streakDays;
    } else if (profile.lastPlayedDateKey == yesterdayKey) {
      newStreak = profile.streakDays + 1;
    } else {
      newStreak = 1;
    }

    final activeDates = <String>{...profile.activeDateKeys, todayKey}.toList();
    if (activeDates.length > 60) {
      activeDates.removeRange(0, activeDates.length - 60);
    }

    // Daily Sprint tracking
    final sprintTarget = dailySprintSkillsFor(profile, now);
    final prevCompletedDaily = profile.dailySprintDateKey == todayKey
        ? List<SkillType>.from(profile.completedDailySkills)
        : <SkillType>[];
    final wasSprintDone = sprintTarget.every(prevCompletedDaily.contains);
    if (sprintTarget.contains(skill) && !prevCompletedDaily.contains(skill)) {
      prevCompletedDaily.add(skill);
    }
    final isSprintDoneNow = sprintTarget.every(prevCompletedDaily.contains);
    final completedDailySprintNow = !wasSprintDone && isSprintDoneNow;
    if (completedDailySprintNow) {
      xpEarned += 100; // Daily Sprint completion bonus!
    }

    // Personal best
    final prevBest = profile.bestGameScores[skill] ?? 0;
    final isNewBest = score > prevBest;

    final newSkillScores = Map<SkillType, int>.from(profile.skillScores)
      ..[skill] = newSkillScore;
    final newSkillLevels = Map<SkillType, int>.from(profile.skillLevels)
      ..[skill] = newSkillLevel;
    final newBestScores = Map<SkillType, int>.from(profile.bestGameScores)
      ..[skill] = isNewBest ? score : prevBest;

    // Track English Lesson star completion if this session was a lesson
    final updatedLessons = Map<String, int>.from(profile.completedLessons);
    if (lessonId != null) {
      final earnedStars = accuracy >= 0.9 ? 3 : (accuracy >= 0.65 ? 2 : 1);
      final prevStars = updatedLessons[lessonId] ?? 0;
      if (earnedStars > prevStars) {
        updatedLessons[lessonId] = earnedStars;
      }
    }

    // Record seen questions in SQLite so future rounds stay fresh
    if (seenQuestionIds.isNotEmpty && contentDb.isReady) {
      await contentDb.markQuestionsSeen(
        profileId: profile.id,
        questionIds: seenQuestionIds,
      );
    }

    // Badges evaluation
    final unlocked = Set<String>.from(profile.unlockedBadges);
    final newlyUnlockedIds = <String>[];
    void grant(String id) {
      if (!unlocked.contains(id)) {
        unlocked.add(id);
        newlyUnlockedIds.add(id);
      }
    }

    grant('first_sprint');
    if (completedDailySprintNow) grant('daily_champion');
    if (accuracy >= 0.999) grant('perfect_round');
    if (newStreak >= 3) grant('streak_3');
    if ((newSkillLevels[SkillType.math] ?? 1) >= 3) grant('math_whiz');
    if ((newSkillLevels[SkillType.reading] ?? 1) >= 3) grant('word_wizard');
    if ((newSkillLevels[SkillType.memory] ?? 1) >= 3) grant('memory_master');
    if ((newSkillLevels[SkillType.logic] ?? 1) >= 3) grant('logic_legend');
    if (updatedLessons.length >= 3) grant('english_star');

    final record = GameSessionRecord(
      id: 'sess_${now.microsecondsSinceEpoch}',
      skill: skill,
      score: score,
      correctCount: correctCount,
      totalQuestions: totalQuestions,
      xpEarned: xpEarned,
      durationSeconds: durationSeconds,
      playedAt: now,
    );

    final updatedSessions = [record, ...profile.recentSessions];
    if (updatedSessions.length > 50) {
      updatedSessions.removeRange(50, updatedSessions.length);
    }

    final prevLevel = profile.level;
    final updatedProfile = profile.copyWith(
      xp: profile.xp + xpEarned,
      streakDays: newStreak,
      lastPlayedDateKey: todayKey,
      activeDateKeys: activeDates,
      skillScores: newSkillScores,
      skillLevels: newSkillLevels,
      bestGameScores: newBestScores,
      unlockedBadges: unlocked.toList(),
      completedLessons: updatedLessons,
      dailySprintDateKey: todayKey,
      completedDailySkills: prevCompletedDaily,
      recentSessions: updatedSessions,
    );

    _profiles = _profiles
        .map((p) => p.id == profile.id ? updatedProfile : p)
        .toList();
    notifyListeners();
    await _persist();

    return SessionOutcome(
      record: record,
      scoreDelta: scoreDelta,
      previousSkillScore: prevSkillScore,
      newSkillScore: newSkillScore,
      leveledUpSkill: newSkillLevel > prevSkillLevel,
      promotedToTier: promotedToTier,
      leveledUpOverall: updatedProfile.level > prevLevel,
      completedDailySprintNow: completedDailySprintNow,
      newBadges: newlyUnlockedIds.map(BadgeDefinition.byId).toList(),
      isNewPersonalBest: isNewBest,
    );
  }

  Future<void> _persist() async {
    await _storage.save(
      profiles: _profiles,
      activeProfileId: _activeProfileId,
    );
  }
}
