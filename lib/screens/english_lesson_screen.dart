import 'package:material_ui/material_ui.dart';
import '../models/english_lesson.dart';
import '../models/kid_profile.dart';
import '../models/skill_type.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/sparky_mascot.dart';
import '../widgets/sprint_widgets.dart';
import 'game_play_screen.dart';

/// Displays an interactive English Lesson:
/// 1. Quick Learn Cards taught by Sparky
/// 2. Launches the lesson's SQLite-backed practice quiz!
class EnglishLessonIntroScreen extends StatefulWidget {
  final AppState appState;
  final EnglishLesson lesson;

  const EnglishLessonIntroScreen({
    super.key,
    required this.appState,
    required this.lesson,
  });

  @override
  State<EnglishLessonIntroScreen> createState() =>
      _EnglishLessonIntroScreenState();
}

class _EnglishLessonIntroScreenState extends State<EnglishLessonIntroScreen> {
  int _cardIndex = 0;

  void _startPractice() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => GamePlayScreen(
          appState: widget.appState,
          skill: SkillType.reading,
          englishLesson: widget.lesson,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lesson = widget.lesson;
    final cards = lesson.learnCards;
    final current = cards.isNotEmpty ? cards[_cardIndex] : null;
    final isLastCard = cards.isEmpty || _cardIndex >= cards.length - 1;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(lesson.title),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            children: [
              // Header badge
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: lesson.color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${lesson.ageBand.title} • ${lesson.ageBand.ageRange}',
                      style: TextStyle(
                        color: lesson.color,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  Text(
                    'Tip ${_cardIndex + 1} of ${cards.length}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Sparky + Teaching Card
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: lesson.color.withValues(alpha: 0.35),
                          width: 2,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SparkyMascot(
                            size: 76,
                            mood: SparkyMood.happy,
                          ),
                          const SizedBox(height: 12),
                          if (current != null) ...[
                            Container(
                              width: 84,
                              height: 84,
                              decoration: BoxDecoration(
                                color: lesson.color.withValues(alpha: 0.12),
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                current.emoji,
                                style: const TextStyle(fontSize: 44),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              current.title,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              current.detail,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                                height: 1.4,
                              ),
                            ),
                          ],
                          const SizedBox(height: 20),
                          // Dot indicator
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(cards.length, (i) {
                              final active = i == _cardIndex;
                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                margin: const EdgeInsets.symmetric(horizontal: 4),
                                width: active ? 24 : 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: active
                                      ? lesson.color
                                      : AppColors.border,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              );
                            }),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // Controls
              Row(
                children: [
                  if (_cardIndex > 0) ...[
                    Expanded(
                      child: SprintButton(
                        label: 'Back',
                        color: Colors.white,
                        shadowColor: AppColors.border,
                        textColor: AppColors.textPrimary,
                        onPressed: () => setState(() => _cardIndex--),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    flex: 2,
                    child: SprintButton(
                      label: isLastCard
                          ? 'Start Practice (${lesson.questionCount} Qs)'
                          : 'Next Tip',
                      icon: isLastCard
                          ? Icons.play_arrow_rounded
                          : Icons.arrow_forward_rounded,
                      color: lesson.color,
                      shadowColor: AppColors.readingDark,
                      onPressed: isLastCard
                          ? _startPractice
                          : () => setState(() => _cardIndex++),
                    ),
                  ),
                ],
              ),
              if (!isLastCard) ...[
                const SizedBox(height: 8),
                TextButton(
                  onPressed: _startPractice,
                  child: const Text(
                    'Skip tips & jump to practice',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
