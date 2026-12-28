import 'package:material_ui/material_ui.dart';
import '../models/kid_profile.dart';
import '../models/skill_type.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/sprint_widgets.dart';
import 'english_lesson_screen.dart';
import 'game_play_screen.dart';

class GamesTab extends StatefulWidget {
  final AppState appState;

  const GamesTab({super.key, required this.appState});

  @override
  State<GamesTab> createState() => _GamesTabState();
}

class _GamesTabState extends State<GamesTab> {
  SkillType? _filter;
  bool _showAllTierLessons = false;

  @override
  Widget build(BuildContext context) {
    final profile = widget.appState.activeProfile!;
    final skills = _filter == null ? SkillType.values : [_filter!];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Brain Arcade',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 4),
          const Text(
            'Every skill adapts independently at your own pace — pick any lesson or game!',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 14),

          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _FilterChip(
                  label: 'All Games',
                  selected: _filter == null,
                  color: AppColors.primary,
                  onTap: () => setState(() => _filter = null),
                ),
                ...SkillType.values.map(
                  (skill) => Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: _FilterChip(
                      label: '${skill.emoji} ${skill.label}',
                      selected: _filter == skill,
                      color: skill.primaryColor,
                      onTap: () => setState(() => _filter = skill),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // English Lessons Section (visible on All or Words filter)
          if (_filter == null || _filter == SkillType.reading) ...[
            _buildEnglishLessonsSection(context, profile),
            const SizedBox(height: 20),
          ],

          // Brain Games Section
          Text(
            'Skill Games',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 12),

          ...skills.map((skill) {
            final best = profile.bestGameScores[skill] ?? 0;
            final skillTier = profile.tierForSkill(skill);
            final skillScore = profile.skillScores[skill] ?? 250;

            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.border, width: 1.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            gradient: skill.gradient,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          alignment: Alignment.center,
                          child: Icon(skill.icon, color: Colors.white, size: 30),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    skill.gameTitle,
                                    style: const TextStyle(
                                      fontSize: 19,
                                      fontWeight: FontWeight.w900,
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
                                      color: skill.primaryColor
                                          .withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      skillTier.shortLabel,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: skill.darkColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                skill.fullLabel,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      skill.gameTagline,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textPrimary,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        StatPill(
                          emoji: '🏅',
                          text: 'Best: $best',
                          backgroundColor:
                              AppColors.gold.withValues(alpha: 0.18),
                          textColor: AppColors.goldDark,
                        ),
                        const SizedBox(width: 8),
                        StatPill(
                          emoji: '⚡',
                          text: 'Skill: $skillScore',
                          backgroundColor:
                              skill.primaryColor.withValues(alpha: 0.14),
                          textColor: skill.darkColor,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SprintButton(
                      label: 'Play ${skill.gameTitle}',
                      icon: Icons.play_arrow_rounded,
                      height: 48,
                      color: skill.primaryColor,
                      shadowColor: skill.darkColor,
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => GamePlayScreen(
                              appState: widget.appState,
                              skill: skill,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildEnglishLessonsSection(BuildContext context, KidProfile profile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '📚 English Lessons',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            TextButton(
              onPressed: () =>
                  setState(() => _showAllTierLessons = !_showAllTierLessons),
              child: Text(
                _showAllTierLessons
                    ? 'My Level (${profile.englishTier.shortLabel})'
                    : 'Show All Levels (1–4)',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Builder(
          builder: (context) {
            final lessons = widget.appState.englishLessonsFor(
              _showAllTierLessons ? null : profile.englishTier,
            );
            if (lessons.isEmpty) {
              return const SizedBox.shrink();
            }
            return Column(
              children: lessons.map((lesson) {
                final stars = profile.completedLessons[lesson.id] ?? 0;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => EnglishLessonIntroScreen(
                            appState: widget.appState,
                            lesson: lesson,
                          ),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: stars > 0
                              ? lesson.color.withValues(alpha: 0.45)
                              : AppColors.border,
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: lesson.color.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              lesson.emoji,
                              style: const TextStyle(fontSize: 26),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        lesson.title,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 15,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                    if (_showAllTierLessons) ...[
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.surfaceTint,
                                          borderRadius:
                                              BorderRadius.circular(999),
                                        ),
                                        child: Text(
                                          lesson.tier.levelLabel,
                                          style: const TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.primaryDark,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  lesson.subtitle,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  stars > 0
                                      ? '${'⭐' * stars} Completed • Tap to review'
                                      : '${lesson.learnCards.length} Tips + ${lesson.questionCount} Questions',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: stars > 0
                                        ? AppColors.goldDark
                                        : lesson.color,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.play_circle_fill_rounded,
                            color: lesson.color,
                            size: 32,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? color : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? color : AppColors.border,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : AppColors.textPrimary,
            fontWeight: FontWeight.w800,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
