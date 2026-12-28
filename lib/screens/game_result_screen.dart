import 'package:material_ui/material_ui.dart';
import '../models/english_lesson.dart';
import '../models/kid_profile.dart';
import '../models/skill_type.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/sparky_mascot.dart';
import '../widgets/sprint_widgets.dart';
import 'game_play_screen.dart';

class GameResultScreen extends StatelessWidget {
  final AppState appState;
  final SessionOutcome outcome;
  final bool fromDailySprint;
  final EnglishLesson? englishLesson;

  const GameResultScreen({
    super.key,
    required this.appState,
    required this.outcome,
    required this.fromDailySprint,
    this.englishLesson,
  });

  @override
  Widget build(BuildContext context) {
    final profile = appState.activeProfile;
    final record = outcome.record;
    final skill = record.skill;
    final accuracyPct = (record.accuracy * 100).round();
    final nextSprintSkill =
        (fromDailySprint && profile != null) ? appState.nextDailySprintSkill(profile) : null;

    final headline = switch (record.stars) {
      3 => 'Superstar Sprint!',
      2 => 'Awesome Job!',
      _ => 'Great Effort!',
    };

    final sparkyMessage = outcome.completedDailySprintNow
        ? 'WOAH! You finished your entire Daily Sprint and earned +100 Bonus XP!'
        : englishLesson != null
            ? 'Awesome work finishing "${englishLesson!.title}"!'
            : record.stars == 3
                ? 'Your brain was on fire in ${skill.gameTitle}!'
                : 'Every round makes your brain stronger. Keep sprinting!';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  SparkyMascot(
                    size: 108,
                    mood: record.stars >= 2
                        ? SparkyMood.excited
                        : SparkyMood.proud,
                  ),
                  const SizedBox(height: 12),
                  // Stars Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(3, (i) {
                      final earned = i < record.stars;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Icon(
                          Icons.star_rounded,
                          size: i == 1 ? 54 : 42,
                          color: earned ? AppColors.gold : AppColors.border,
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    headline,
                    style: Theme.of(context).textTheme.displaySmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    sparkyMessage,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),

                  // Daily Sprint Completion Celebration Banner
                  if (outcome.completedDailySprintNow) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.primary, Color(0xFF7C3AED)],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        children: [
                          Text('🏆', style: TextStyle(fontSize: 34)),
                          SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Daily Sprint Complete!',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  '+100 Bonus XP added to your profile!',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Stats Grid Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppColors.border, width: 1.5),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _MetricTile(
                                label: 'Score',
                                value: '${record.score}',
                                badge: outcome.isNewPersonalBest ? 'NEW BEST!' : null,
                                color: skill.primaryColor,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _MetricTile(
                                label: 'Accuracy',
                                value: '$accuracyPct%',
                                badge: '${record.correctCount}/${record.totalQuestions}',
                                color: AppColors.success,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _MetricTile(
                                label: 'XP Earned',
                                value: '+${record.xpEarned}',
                                badge: outcome.leveledUpOverall ? 'LEVEL UP!' : null,
                                color: AppColors.goldDark,
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 28, color: AppColors.border),
                        Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                gradient: skill.gradient,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              alignment: Alignment.center,
                              child: Icon(skill.icon, color: Colors.white, size: 24),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${skill.fullLabel} Score',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textSecondary,
                                      fontSize: 13,
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      Text(
                                        '${outcome.newSkillScore}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w900,
                                          fontSize: 22,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.success.withValues(alpha: 0.14),
                                          borderRadius: BorderRadius.circular(999),
                                        ),
                                        child: Text(
                                          '+${outcome.scoreDelta}',
                                          style: const TextStyle(
                                            color: AppColors.successDark,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            if (outcome.promotedToTier != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${outcome.promotedToTier!.emoji} ${outcome.promotedToTier!.title}!',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primaryDark,
                                    fontSize: 12,
                                  ),
                                ),
                              )
                            else if (outcome.leveledUpSkill)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.gold.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Text(
                                  '⬆️ Skill Up!',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.goldDark,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Newly unlocked badges
                  if (outcome.newBadges.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFBEB),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.gold.withValues(alpha: 0.6),
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '🎉 New Badge Unlocked!',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                              color: AppColors.goldDark,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ...outcome.newBadges.map(
                            (b) => Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Row(
                                children: [
                                  Text(b.emoji, style: const TextStyle(fontSize: 28)),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          b.title,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 15,
                                          ),
                                        ),
                                        Text(
                                          b.description,
                                          style: const TextStyle(
                                            color: AppColors.textSecondary,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),

                  // Action Buttons
                  if (nextSprintSkill != null) ...[
                    SprintButton(
                      label: 'Next Sprint: ${nextSprintSkill.gameTitle}',
                      icon: Icons.play_arrow_rounded,
                      color: nextSprintSkill.primaryColor,
                      shadowColor: nextSprintSkill.darkColor,
                      onPressed: () {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (_) => GamePlayScreen(
                              appState: appState,
                              skill: nextSprintSkill,
                              fromDailySprint: true,
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                  ],

                  SprintButton(
                    label: nextSprintSkill != null ? 'Back to Home' : 'Continue',
                    icon: Icons.home_rounded,
                    color: nextSprintSkill != null
                        ? Colors.white
                        : AppColors.primary,
                    shadowColor: nextSprintSkill != null
                        ? AppColors.border
                        : AppColors.primaryDark,
                    textColor: nextSprintSkill != null
                        ? AppColors.textPrimary
                        : Colors.white,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(height: 12),
                  TextButton.icon(
                    onPressed: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (_) => GamePlayScreen(
                            appState: appState,
                            skill: skill,
                            fromDailySprint: fromDailySprint,
                            englishLesson: englishLesson,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.replay_rounded),
                    label: Text(
                      englishLesson != null
                          ? 'Practice Lesson Again'
                          : 'Play ${skill.gameTitle} Again',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (record.stars >= 2 || outcome.completedDailySprintNow)
            const Positioned.fill(child: ConfettiBurst()),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  final String label;
  final String value;
  final String? badge;
  final Color color;

  const _MetricTile({
    required this.label,
    required this.value,
    this.badge,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
          if (badge != null) ...[
            const SizedBox(height: 2),
            Text(
              badge!,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: color,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}
