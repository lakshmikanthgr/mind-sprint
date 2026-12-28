import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mindsprint/games/game_engine.dart';
import 'package:mindsprint/main.dart';
import 'package:mindsprint/models/kid_profile.dart';
import 'package:mindsprint/services/app_state.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Adaptive Game Engines', () {
    test('MathEngine generates valid questions across all age bands', () {
      for (final band in AgeBand.values) {
        final qs = MathEngine.generateSession(
          ageBand: band,
          skillLevel: 3,
          random: Random(123),
        );
        expect(qs.length, 8);
        for (final q in qs) {
          expect(q.options.length, 4);
          expect(q.options.toSet().length, 4);
          expect(q.correctIndex, inInclusiveRange(0, 3));
        }
      }
    });

    test('WordEngine mixes choice and scramble rounds across all age bands', () {
      for (final band in AgeBand.values) {
        final rounds = WordEngine.generateSession(
          ageBand: band,
          skillLevel: 2,
          random: Random(42),
        );
        expect(rounds.length, 7);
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

    test('MemoryEngine generates valid grids and targets across all age bands', () {
      for (final band in AgeBand.values) {
        final rounds = MemoryEngine.generateSession(
          ageBand: band,
          skillLevel: 4,
          random: Random(7),
        );
        expect(rounds.length, 5);
        for (final r in rounds) {
          expect(r.gridSize, inInclusiveRange(3, 5));
          expect(r.targetCells.isNotEmpty, isTrue);
          for (final cell in r.targetCells) {
            expect(cell, inInclusiveRange(0, r.gridSize * r.gridSize - 1));
          }
        }
      }
    });

    test('LogicEngine generates valid puzzles across all age bands', () {
      for (final band in AgeBand.values) {
        final qs = LogicEngine.generateSession(
          ageBand: band,
          skillLevel: 2,
          random: Random(99),
        );
        expect(qs.length, 7);
        for (final q in qs) {
          expect(q.options.length, 4);
          expect(q.correctIndex, inInclusiveRange(0, 3));
        }
      }
    });
  });

  group('AppState & Persistence', () {
    test('creates profiles, tracks daily sprint, and unlocks badges', () async {
      final state = AppState();
      await state.init();
      expect(state.activeProfile, isNull);

      final kid = await state.addProfile(
        name: 'Maya',
        age: 8,
        avatarId: 'owl',
      );
      expect(kid.ageBand, AgeBand.adventurer);
      expect(state.profiles.length, 1);

      final daily = state.dailySprintSkillsFor(kid);
      expect(daily.length, 3);
      expect(daily.toSet().length, 3);

      // Complete all 3 daily sprint skills
      SessionOutcome? lastOutcome;
      for (final skill in daily) {
        lastOutcome = await state.recordGameSession(
          skill: skill,
          score: 800,
          correctCount: 8,
          totalQuestions: 8,
          durationSeconds: 45,
        );
      }

      final updated = state.activeProfile!;
      expect(updated.streakDays, 1);
      expect(state.isDailySprintComplete(updated), isTrue);
      expect(lastOutcome!.completedDailySprintNow, isTrue);
      expect(updated.unlockedBadges, contains('first_sprint'));
      expect(updated.unlockedBadges, contains('perfect_round'));
      expect(updated.unlockedBadges, contains('daily_champion'));

      // Verify persistence reloads cleanly in a new AppState
      final reloaded = AppState();
      await reloaded.init();
      expect(reloaded.profiles.length, 1);
      expect(reloaded.activeProfile!.name, 'Maya');
      expect(reloaded.activeProfile!.totalGamesPlayed, 3);
    });
  });

  group('MindSprint UI Flow', () {
    testWidgets('Onboarding creates kid profile and opens Today Daily Sprint',
        (WidgetTester tester) async {
      final state = AppState();
      await state.init();

      await tester.pumpWidget(MindSprintApp(appState: state));
      await tester.pump();

      expect(find.text('Welcome to MindSprint!'), findsOneWidget);

      // Enter kid name and select age 10 (Champion)
      await tester.enterText(find.byType(TextField), 'Leo');
      await tester.pump();

      await tester.ensureVisible(find.text('10'));
      await tester.tap(find.text('10'));
      await tester.pump();
      expect(find.textContaining('Champion Track'), findsOneWidget);

      await tester.ensureVisible(find.text("Let's Start Sprinting!"));
      await tester.tap(find.text("Let's Start Sprinting!"));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      // Should land on Today tab with Daily Sprint
      expect(find.text("TODAY'S DAILY SPRINT"), findsOneWidget);
      expect(find.text('Leo'), findsOneWidget);

      // Switch to Games tab
      await tester.tap(find.text('Games'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Brain Arcade'), findsOneWidget);
      expect(find.text('Rocket Math'), findsOneWidget);

      // Launch Rocket Math and confirm live game HUD renders
      await tester.ensureVisible(find.text('Play Rocket Math'));
      await tester.pump();
      await tester.tap(find.text('Play Rocket Math'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('1 / 8'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Switch to Progress tab
      await tester.tap(find.text('Progress'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Trophies & Badges'), findsOneWidget);

      // Switch to Parents tab (shows parent math gate)
      await tester.tap(find.text('Parents'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Parent Area'), findsOneWidget);
    });
  });
}
