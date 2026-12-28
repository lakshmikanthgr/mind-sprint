import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:mindsprint/games/game_engine.dart';
import 'package:mindsprint/main.dart';
import 'package:mindsprint/models/kid_profile.dart';
import 'package:mindsprint/models/skill_type.dart';
import 'package:mindsprint/services/app_state.dart';
import 'package:mindsprint/services/content_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Adaptive Game Engines (Levels 1–4)', () {
    test('MathEngine generates valid questions across all 4 skill tiers', () {
      for (final tier in SkillTier.values) {
        final qs = MathEngine.generateSession(
          tier: tier,
          skillLevel: tier.startingSkillLevel,
          random: Random(123),
        );
        expect(qs.length, tier == SkillTier.sprout ? 6 : 8);
        for (final q in qs) {
          expect(q.options.length, 4);
          expect(q.options.toSet().length, 4);
          expect(q.correctIndex, inInclusiveRange(0, 3));
        }
      }
    });

    test('WordEngine mixes choice and scramble rounds across all 4 tiers', () {
      for (final tier in SkillTier.values) {
        final rounds = WordEngine.generateSession(
          tier: tier,
          skillLevel: tier.startingSkillLevel,
          random: Random(42),
        );
        expect(rounds.length, tier == SkillTier.sprout ? 6 : 7);
        expect(rounds.any((r) => r.isScramble), isTrue);
        expect(rounds.any((r) => !r.isScramble), isTrue);
        for (final r in rounds) {
          if (r.isScramble) {
            final s = r.scramble!;
            expect(s.scrambledLetters.length, s.answer.length);
            expect(
              List<String>.from(s.scrambledLetters)..sort(),
              s.answer.split('')..sort(),
            );
          } else {
            final c = r.choice!;
            expect(c.options.length, 4);
            expect(c.correctIndex, inInclusiveRange(0, 3));
          }
        }
      }
    });

    test('MemoryEngine scales from 2x2 (Sprout) up to 5x5 (Champion)', () {
      for (final tier in SkillTier.values) {
        final rounds = MemoryEngine.generateSession(
          tier: tier,
          skillLevel: tier.startingSkillLevel,
          random: Random(7),
        );
        expect(rounds.length, 5);
        if (tier == SkillTier.sprout) {
          expect(rounds.first.gridSize, 2);
        }
        for (final r in rounds) {
          expect(r.gridSize, inInclusiveRange(2, 5));
          expect(r.targetCells.isNotEmpty, isTrue);
          for (final cell in r.targetCells) {
            expect(cell, inInclusiveRange(0, r.gridSize * r.gridSize - 1));
          }
        }
      }
    });

    test('LogicEngine generates valid puzzles across all 4 skill tiers', () {
      for (final tier in SkillTier.values) {
        final qs = LogicEngine.generateSession(
          tier: tier,
          skillLevel: tier.startingSkillLevel,
          random: Random(99),
        );
        expect(qs.length, tier == SkillTier.sprout ? 6 : 7);
        for (final q in qs) {
          expect(q.options.length, 4);
          expect(q.correctIndex, inInclusiveRange(0, 3));
        }
      }
    });
  });

  group('SQLite ContentDatabase & English Lessons', () {
    test('seeds all 12 English lessons and 180+ questions with anti-repeat',
        () async {
      final db = ContentDatabase(customDbPath: inMemoryDatabasePath);
      await db.init();

      final totalCount = await db.totalQuestionCount();
      expect(totalCount, greaterThanOrEqualTo(180));

      final allLessons = await db.getEnglishLessons();
      expect(allLessons.length, 12);

      // 3 lessons per tier (sprout, explorer, adventurer, champion)
      for (final tier in SkillTier.values) {
        final tierLessons = await db.getEnglishLessons(tier: tier);
        expect(tierLessons.length, 3);
        for (final lesson in tierLessons) {
          expect(lesson.learnCards.length, 3);
          final qs = await db.getLessonQuestions(lesson.id);
          expect(qs.length, greaterThanOrEqualTo(6));
        }
      }

      // Verify anti-repeat prioritizes unseen questions
      final firstBatch = await db.getAdaptiveChoiceQuestions(
        skill: 'reading',
        tier: SkillTier.sprout,
        profileId: 'kid_test',
        limit: 6,
      );
      expect(firstBatch.length, 6);
      final firstIds = firstBatch.map((q) => q.id!).toSet();
      await db.markQuestionsSeen(profileId: 'kid_test', questionIds: firstIds);

      final secondBatch = await db.getAdaptiveChoiceQuestions(
        skill: 'reading',
        tier: SkillTier.sprout,
        profileId: 'kid_test',
        limit: 6,
      );
      final secondIds = secondBatch.map((q) => q.id!).toSet();
      expect(firstIds.intersection(secondIds), isEmpty);

      await db.close();
    });
  });

  group('Per-Skill Adaptive Levels & Legacy Migration', () {
    test('promotes Math independently from Sprout to Explorer without changing other skills',
        () async {
      final db = ContentDatabase(customDbPath: inMemoryDatabasePath);
      final state = AppState(contentDb: db);
      await state.init();

      final kid = await state.addProfile(
        name: 'Aanya',
        startingTier: SkillTier.sprout,
        avatarId: 'owl',
      );
      expect(kid.tierForSkill(SkillType.math), SkillTier.sprout);
      expect(kid.tierForSkill(SkillType.reading), SkillTier.sprout);

      // Two high-accuracy Math rounds take Math from Lv 1 -> Lv 2 -> Lv 3 (Explorer!)
      final first = await state.recordGameSession(
        skill: SkillType.math,
        score: 700,
        correctCount: 6,
        totalQuestions: 6,
        durationSeconds: 40,
      );
      expect(first.promotedToTier, isNull);

      final second = await state.recordGameSession(
        skill: SkillType.math,
        score: 750,
        correctCount: 6,
        totalQuestions: 6,
        durationSeconds: 38,
      );
      expect(second.promotedToTier, SkillTier.explorer);

      final updated = state.activeProfile!;
      expect(updated.tierForSkill(SkillType.math), SkillTier.explorer);
      expect(updated.tierForSkill(SkillType.reading), SkillTier.sprout);
      expect(updated.unlockedBadges, contains('math_whiz'));

      // Parent can independently adjust Reading to Adventurer
      await state.setSkillTier(
        profileId: updated.id,
        skill: SkillType.reading,
        tier: SkillTier.adventurer,
      );
      expect(
        state.activeProfile!.tierForSkill(SkillType.reading),
        SkillTier.adventurer,
      );

      // Complete 3 English lessons to unlock English Star badge
      for (final lessonId in [
        'eng_sprout_abc',
        'eng_sprout_animals',
        'eng_sprout_everyday',
      ]) {
        await state.recordGameSession(
          skill: SkillType.reading,
          score: 700,
          correctCount: 6,
          totalQuestions: 6,
          durationSeconds: 40,
          lessonId: lessonId,
        );
      }
      expect(state.activeProfile!.unlockedBadges, contains('english_star'));

      await db.close();
    });

    test('migrates legacy age-based profile JSON seamlessly to SkillTier', () {
      final legacyJson = {
        'id': 'kid_legacy',
        'name': 'Sam',
        'age': 8,
        'avatarId': 'fox',
        'xp': 300,
        'skillScores': {'math': 270, 'reading': 260, 'memory': 250, 'logic': 250},
        'skillLevels': {'math': 1, 'reading': 1, 'memory': 1, 'logic': 1},
        'bestGameScores': {'math': 700},
      };
      final migrated = KidProfile.fromJson(legacyJson);
      expect(migrated.startingTier, SkillTier.adventurer);
      expect(migrated.tierForSkill(SkillType.math), SkillTier.adventurer);
      expect(migrated.xp, 300);
    });
  });

  group('MindSprint UI Flow', () {
    testWidgets('Onboarding Starting Level 1 Sprout opens Today & English Lesson',
        (WidgetTester tester) async {
      final db = ContentDatabase(useMemoryOnly: true);
      final state = AppState(contentDb: db);
      await tester.runAsync(() => state.init());

      await tester.pumpWidget(MindSprintApp(appState: state));
      await tester.pump();

      expect(find.text('Welcome to MindSprint!'), findsOneWidget);

      // Enter kid name and select Level 1 • Sprout
      await tester.enterText(find.byType(TextField), 'Milo');
      await tester.pump();

      await tester.ensureVisible(find.text('Level 1 • Sprout'));
      await tester.tap(find.text('Level 1 • Sprout'));
      await tester.pump();

      await tester.ensureVisible(find.text("Let's Start Sprinting!"));
      await tester.tap(find.text("Let's Start Sprinting!"));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      // Should land on Today tab with Daily Sprint & English Lesson Spotlight
      expect(find.text("TODAY'S DAILY SPRINT"), findsOneWidget);
      expect(find.text('Milo'), findsOneWidget);
      expect(find.text('ABC Letter Friends'), findsOneWidget);

      // Switch to Games tab and verify English Lessons
      await tester.tap(find.text('Games'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Brain Arcade'), findsOneWidget);
      expect(find.text('📚 English Lessons'), findsOneWidget);
      expect(find.text('Animals & Sounds'), findsOneWidget);

      // Open an English Lesson and verify Quick Learn Cards render
      await tester.ensureVisible(find.text('Animals & Sounds'));
      await tester.tap(find.text('Animals & Sounds'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Cow says MOO'), findsOneWidget);
      expect(find.text('Tip 1 of 3'), findsOneWidget);

      await db.close();
    });
  });
}
