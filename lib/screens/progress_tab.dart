import 'package:material_ui/material_ui.dart';
import '../models/kid_profile.dart';
import '../models/skill_type.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/sprint_widgets.dart';

class ProgressTab extends StatelessWidget {
  final AppState appState;

  const ProgressTab({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    final profile = appState.activeProfile!;
    final now = DateTime.now();
    final last7Days = List.generate(7, (i) => now.subtract(Duration(days: 6 - i)));
    const weekdayLetters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Score Ring + Level Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: AppColors.border, width: 1.5),
            ),
            child: Column(
              children: [
                SprintScoreRing(score: profile.sprintScore),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    StatPill(
                      emoji: '🔥',
                      text: '${profile.streakDays} Day Streak',
                      backgroundColor: AppColors.streakFlame.withValues(alpha: 0.14),
                      textColor: AppColors.streakFlame,
                    ),
                    const SizedBox(width: 8),
                    StatPill(
                      emoji: '🎮',
                      text: '${profile.totalGamesPlayed} Games',
                      backgroundColor: AppColors.surfaceTint,
                      textColor: AppColors.primaryDark,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Explorer Level ${profile.level}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      '${profile.xpIntoCurrentLevel} / 250 XP',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: profile.levelProgress,
                    minHeight: 10,
                    backgroundColor: AppColors.border,
                    valueColor: const AlwaysStoppedAnimation(AppColors.gold),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // 7-Day Activity Calendar Strip
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.border, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Last 7 Days',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: last7Days.map((day) {
                    final key = appState.todayDateKey(day);
                    final active = profile.activeDateKeys.contains(key);
                    final isToday = key == appState.todayDateKey(now);
                    return Column(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: active
                                ? AppColors.streakFlame
                                : AppColors.background,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isToday
                                  ? AppColors.primary
                                  : (active
                                      ? AppColors.streakFlame
                                      : AppColors.border),
                              width: isToday ? 2.5 : 1.5,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: active
                              ? const Text('🔥', style: TextStyle(fontSize: 18))
                              : Text(
                                  '${day.day}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          weekdayLetters[day.weekday - 1],
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight:
                                isToday ? FontWeight.w900 : FontWeight.w700,
                            color: isToday
                                ? AppColors.primary
                                : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // Skill Pillar Breakdown
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.border, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Skill Breakdown',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 14),
                ...SkillType.values.map((skill) {
                  final score = profile.skillScores[skill] ?? 250;
                  final tier = profile.tierForSkill(skill);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Text(skill.emoji,
                                    style: const TextStyle(fontSize: 18)),
                                const SizedBox(width: 8),
                                Text(
                                  skill.fullLabel,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              '$score • ${tier.shortLabel}',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                                color: skill.darkColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: (score / 1000.0).clamp(0.05, 1.0),
                            minHeight: 10,
                            backgroundColor: AppColors.background,
                            valueColor: AlwaysStoppedAnimation(skill.primaryColor),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Trophy & Badges Showcase
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Trophies & Badges',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              Text(
                '${profile.unlockedBadges.length} / ${BadgeDefinition.all.length}',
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
            itemCount: BadgeDefinition.all.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.25,
            ),
            itemBuilder: (context, idx) {
              final badge = BadgeDefinition.all[idx];
              final unlocked = profile.unlockedBadges.contains(badge.id);

              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: unlocked
                      ? badge.color.withValues(alpha: 0.1)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: unlocked
                        ? badge.color.withValues(alpha: 0.5)
                        : AppColors.border,
                    width: 1.5,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Opacity(
                          opacity: unlocked ? 1.0 : 0.3,
                          child: Text(
                            badge.emoji,
                            style: const TextStyle(fontSize: 30),
                          ),
                        ),
                        Icon(
                          unlocked
                              ? Icons.check_circle_rounded
                              : Icons.lock_outline_rounded,
                          size: 20,
                          color: unlocked
                              ? badge.color
                              : AppColors.textSecondary.withValues(alpha: 0.5),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          badge.title,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                            color: unlocked
                                ? AppColors.textPrimary
                                : AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          badge.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
