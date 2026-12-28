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

  group('Adaptive Game Engines (Ages 3–12)', () {
    test('MathEngine generates valid questions across all 4 age bands', () {
      for (final band in AgeBand.values) {
        final qs = MathEngine.generateSession(
          ageBand: band,
          skillLevel: 3,
          random: Random(123),
        );
        expect(qs.length, band == AgeBand.sprout ? 6 : 8);
        for (final q in qs) {
          expect(q.options.length, 4);
          expect(q.options.toSet().length, 4);
          expect(q.correctIndex, inInclusiveRange(0, 3));
        }
      }
    });

    test('WordEngine mixes choice and scramble rounds across all 4 age bands', () {
      for (final band in AgeBand.values) {
        final rounds = WordEngine.generateSession(
          ageBand: band,
          skillLevel: 2,
          random: Random(42),
        );
        expect(rounds.length, band == AgeBand.sprout ? 6 : 7);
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

    test('MemoryEngine scales from 2x2 (Sprout 3-4) up to 5x5 (Champion)', () {
      for (final band in AgeBand.values) {
        final rounds = MemoryEngine.generateSession(
          ageBand: band,
          skillLevel: 4,
          random: Random(7),
        );
        expect(rounds.length, 5);
        if (band == AgeBand.sprout) {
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

    test('LogicEngine generates valid puzzles across all 4 age bands', () {
      for (final band in AgeBand.values) {
        final qs = LogicEngine.generateSession(
          ageBand: band,
          skillLevel: 2,
          random: Random(99),
        );
        expect(qs.length, band == AgeBand.sprout ? 6 : 7);
        for (final q in qs) {
          expect(q.options.length, 4);
          expect(q.correctIndex, inInclusiveRange(0, 3));
        }
      }
    });
  });

  group('SQLite ContentDatabase & English Lessons', () {
    test('seeds all 12 English lessons and 180+ questions with anti-repeat', () async {
      final db = ContentDatabase(customDbPath: inMemoryDatabasePath);
      await db.init();

      final totalCount = await db.totalQuestionCount();
      expect(totalCount, greaterThanOrEqualTo(180));

      final allLessons = await db.getEnglishLessons();
      expect(allLessons.length, 12);

      // 3 lessons per age band (sprout, explorer, adventurer, champion)
      for (final band in AgeBand.values) {
        final bandLessons = await db.getEnglishLessons(ageBand: band);
        expect(bandLessons.length, 3);
        for (final lesson in bandLessons) {
          expect(lesson.learnCards.length, 3);
          final qs = await db.getLessonQuestions(lesson.id);
          expect(qs.length, greaterThanOrEqualTo(6));
        }
      }

      // Verify anti-repeat prioritizes unseen questions
      final firstBatch = await db.getAdaptiveChoiceQuestions(
        skill: 'reading',
        ageBand: AgeBand.sprout,
        profileId: 'kid_test',
        limit: 6,
      );
      expect(firstBatch.length, 6);
      final firstIds = firstBatch.map((q) => q.id!).toSet();
      await db.markQuestionsSeen(profileId: 'kid_test', questionIds: firstIds);

      final secondBatch = await db.getAdaptiveChoiceQuestions(
        skill: 'reading',
        ageBand: AgeBand.sprout,
        profileId: 'kid_test',
        limit: 6,
      );
      final secondIds = secondBatch.map((q) => q.id!).toSet();
      expect(firstIds.intersection(secondIds), isEmpty);

      await db.close();
    });
  });

  group('AppState & Persistence', () {
    test('creates age 3 profile, tracks daily sprint, English lessons & badges',
        () async {
      final db = ContentDatabase(customDbPath: inMemoryDatabasePath);
      final state = AppState(contentDb: db);
      await state.init();
      expect(state.activeProfile, isNull);

      final kid = await state.addProfile(
        name: 'Aanya',
        age: 3,
        avatarId: 'owl',
      );
      expect(kid.ageBand, AgeBand.sprout);
      expect(state.profiles.length, 1);

      final daily = state.dailySprintSkillsFor(kid);
      expect(daily.length, 3);

      SessionOutcome? lastOutcome;
      for (final skill in daily) {
        lastOutcome = await state.recordGameSession(
          skill: skill,
          score: 800,
          correctCount: 6,
          totalQuestions: 6,
          durationSeconds: 45,
        );
      }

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

      final updated = state.activeProfile!;
      expect(updated.streakDays, 1);
      expect(state.isDailySprintComplete(updated), isTrue);
      expect(lastOutcome!.completedDailySprintNow, isTrue);
      expect(updated.completedLessons.length, 3);
      expect(updated.unlockedBadges, contains('first_sprint'));
      expect(updated.unlockedBadges, contains('perfect_round'));
      expect(updated.unlockedBadges, contains('daily_champion'));
      expect(updated.unlockedBadges, contains('english_star'));

      await db.close();
    });
  });

  group('MindSprint UI Flow', () {
    testWidgets('Onboarding age 3 Little Sprout opens Today & English Lesson',
        (WidgetTester tester) async {
      final db = ContentDatabase(useMemoryOnly: true);
      final state = AppState(contentDb: db);
      await tester.runAsync(() => state.init());

      await tester.pumpWidget(MindSprintApp(appState: state));
      await tester.pump();

      expect(find.text('Welcome to MindSprint!'), findsOneWidget);

      // Enter kid name and select age 3 (Little Sprout)
      await tester.enterText(find.byType(TextField), 'Milo');
      await tester.pump();

      await tester.ensureVisible(find.text('3'));
      await tester.tap(find.text('3'));
      await tester.pump();
      expect(find.textContaining('Little Sprout Track'), findsOneWidget);

      await tester.ensureVisible(find.text("Let's Start Sprinting!"));
      await tester.tap(find.text("Let's Start Sprinting!"));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      // Should land on Today tab with Daily Sprint & English Lesson Spotlight
      expect(find.text("TODAY'S DAILY SPRINT"), findsOneWidget);
      expect(find.text('Milo'), findsOneWidget);
      expect(find.text('ABC Letter Friends'), findsOneWidget);

      // Switch to Games tab and verify English Lessons + Rocket Math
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
