import 'package:material_ui/material_ui.dart';
import '../models/kid_profile.dart';
import '../models/skill_type.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/sparky_mascot.dart';
import '../widgets/sprint_widgets.dart';
import 'english_lesson_screen.dart';
import 'game_play_screen.dart';

class TodayTab extends StatelessWidget {
  final AppState appState;

  const TodayTab({super.key, required this.appState});

  void _launchGame(
    BuildContext context,
    SkillType skill, {
    bool fromDailySprint = false,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => GamePlayScreen(
          appState: appState,
          skill: skill,
          fromDailySprint: fromDailySprint,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = appState.activeProfile!;
    final sprintSkills = appState.dailySprintSkillsFor(profile);
    final completedToday = appState.completedDailySkillsToday(profile);
    final nextSkill = appState.nextDailySprintSkill(profile);
    final allDone = appState.isDailySprintComplete(profile);
    final doneCount = sprintSkills.where(completedToday.contains).length;

    final greeting = allDone
        ? 'High five, ${profile.name}! You crushed today\'s Daily Sprint! 🏆'
        : doneCount == 0
            ? 'Hey ${profile.name}! Ready for your 3-game Daily Brain Sprint?'
            : 'Nice momentum, ${profile.name}! Only ${3 - doneCount} more ${3 - doneCount == 1 ? "game" : "games"} to win today\'s trophy!';

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sparky Greeting Bubble
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.border, width: 1.5),
            ),
            child: Row(
              children: [
                SparkyMascot(
                  size: 68,
                  mood: allDone ? SparkyMood.proud : SparkyMood.happy,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'SPARKY',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                              color: AppColors.primary,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceTint,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${profile.overallTier.emoji} ${profile.overallTier.badgeLabel}',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        greeting,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // Elevate-Style Daily Sprint Hero Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: allDone
                    ? const [Color(0xFF10B981), Color(0xFF059669)]
                    : const [Color(0xFF4F46E5), Color(0xFF6366F1)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: (allDone ? AppColors.success : AppColors.primary)
                      .withValues(alpha: 0.28),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "TODAY'S DAILY SPRINT",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '$doneCount / 3 Complete',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  allDone ? 'Daily Trophy Unlocked! 🏆' : '3 Quick Brain Games',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 16),

                // 3 Daily Game Steps
                ...sprintSkills.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final skill = entry.value;
                  final done = completedToday.contains(skill);
                  final isNext = nextSkill == skill;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: InkWell(
                      onTap: () => _launchGame(
                        context,
                        skill,
                        fromDailySprint: true,
                      ),
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(
                            alpha: isNext ? 0.98 : 0.16,
                          ),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: Colors.white.withValues(
                              alpha: isNext ? 1.0 : 0.28,
                            ),
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: done
                                    ? AppColors.success
                                    : skill.primaryColor,
                                borderRadius: BorderRadius.circular(13),
                              ),
                              alignment: Alignment.center,
                              child: Icon(
                                done ? Icons.check_rounded : skill.icon,
                                color: Colors.white,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Game ${idx + 1} • ${skill.gameTitle}',
                                    style: TextStyle(
                                      color: isNext
                                          ? AppColors.textPrimary
                                          : Colors.white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 15,
                                    ),
                                  ),
                                  Text(
                                    done
                                        ? 'Completed! Tap to replay'
                                        : '${skill.fullLabel} • ${profile.tierForSkill(skill).shortLabel}',
                                    style: TextStyle(
                                      color: isNext
                                          ? AppColors.textSecondary
                                          : Colors.white70,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              done
                                  ? Icons.verified_rounded
                                  : Icons.play_circle_fill_rounded,
                              color: done
                                  ? (isNext ? AppColors.success : Colors.white)
                                  : (isNext
                                      ? skill.primaryColor
                                      : Colors.white70),
                              size: 28,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),

                const SizedBox(height: 8),
                SprintButton(
                  label: allDone
                      ? 'Bonus Replay: ${sprintSkills.first.gameTitle}'
                      : doneCount == 0
                          ? 'Start Daily Sprint'
                          : 'Continue: ${nextSkill!.gameTitle}',
                  icon: Icons.bolt_rounded,
                  color: AppColors.gold,
                  shadowColor: AppColors.goldDark,
                  textColor: AppColors.textPrimary,
                  onPressed: () => _launchGame(
                    context,
                    nextSkill ?? sprintSkills.first,
                    fromDailySprint: true,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // Featured English Lesson Spotlight
          Builder(
            builder: (context) {
              final lessons = appState.englishLessonsFor(profile.englishTier);
              if (lessons.isEmpty) return const SizedBox.shrink();
              final nextLesson = lessons.firstWhere(
                (l) => !profile.completedLessons.containsKey(l.id),
                orElse: () => lessons.first,
              );
              final completedInBand = lessons
                  .where((l) => profile.completedLessons.containsKey(l.id))
                  .length;

              return Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => EnglishLessonIntroScreen(
                          appState: appState,
                          lesson: nextLesson,
                        ),
                      ),
                    );
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: AppColors.readingPrimary.withValues(alpha: 0.45),
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            gradient: SkillType.reading.gradient,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            nextLesson.emoji,
                            style: const TextStyle(fontSize: 28),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Text(
                                    'ENGLISH LESSON',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.readingDark,
                                      letterSpacing: 0.6,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '$completedInBand/${lessons.length} done',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                nextLesson.title,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                nextLesson.subtitle,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 18,
                          color: AppColors.readingPrimary,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),

          // Quick Skill Powers Grid
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Your Brain Powers',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              Text(
                'Score ${profile.sprintScore}',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: SkillType.values.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.32,
            ),
            itemBuilder: (context, idx) {
              final skill = SkillType.values[idx];
              final score = profile.skillScores[skill] ?? 250;
              final skillTier = profile.tierForSkill(skill);

              return GestureDetector(
                onTap: () => _launchGame(context, skill),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.border, width: 1.5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              gradient: skill.gradient,
                              borderRadius: BorderRadius.circular(11),
                            ),
                            alignment: Alignment.center,
                            child: Icon(skill.icon, color: Colors.white, size: 20),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: skill.primaryColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${skillTier.emoji} L${skillTier.tierNumber}',
                              style: TextStyle(
                                color: skill.darkColor,
                                fontWeight: FontWeight.w800,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            skill.gameTitle,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '$score pts • ${skill.label}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
