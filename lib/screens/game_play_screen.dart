import 'dart:async';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../games/game_engine.dart';
import '../models/english_lesson.dart';
import '../models/kid_profile.dart';
import '../models/skill_type.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/sprint_widgets.dart';
import 'game_result_screen.dart';

class GamePlayScreen extends StatefulWidget {
  final AppState appState;
  final SkillType skill;
  final bool fromDailySprint;
  final EnglishLesson? englishLesson;

  const GamePlayScreen({
    super.key,
    required this.appState,
    required this.skill,
    this.fromDailySprint = false,
    this.englishLesson,
  });

  @override
  State<GamePlayScreen> createState() => _GamePlayScreenState();
}

class _GamePlayScreenState extends State<GamePlayScreen> {
  late final DateTime _startedAt;
  late final SkillTier _skillTier;
  late final int _skillLevel;
  late final String _profileId;

  bool _loading = true;
  final Set<String> _seenQuestionIds = {};

  // Game data per skill
  List<ChoiceQuestion> _choiceQuestions = const [];
  List<WordRound> _wordRounds = const [];
  List<MemoryRound> _memoryRounds = const [];

  int _currentIndex = 0;
  int _score = 0;
  int _combo = 0;
  int _correctCount = 0;

  // Choice state
  int? _selectedOption;
  bool _answered = false;
  bool _lastCorrect = false;
  String? _feedbackText;

  // Word scramble state
  List<int> _pickedTileIndices = [];

  // Memory Matrix state
  bool _memoryShowingPattern = true;
  Set<int> _memoryTappedCorrect = {};
  int? _memoryWrongCell;
  Timer? _memoryTimer;
  Timer? _autoAdvanceTimer;

  bool _submitting = false;

  int get _totalRounds {
    if (widget.englishLesson != null) return _choiceQuestions.length;
    return switch (widget.skill) {
      SkillType.math => _choiceQuestions.length,
      SkillType.logic => _choiceQuestions.length,
      SkillType.reading => _wordRounds.length,
      SkillType.memory => _memoryRounds.length,
    };
  }

  @override
  void initState() {
    super.initState();
    _startedAt = DateTime.now();
    final profile = widget.appState.activeProfile!;
    _skillTier = profile.tierForSkill(widget.skill);
    _skillLevel = profile.skillLevels[widget.skill] ?? 1;
    _profileId = profile.id;

    _loadSessionData();
  }

  Future<void> _loadSessionData() async {
    final db = widget.appState.contentDb;

    if (widget.englishLesson != null) {
      final qs = await db.getLessonQuestions(widget.englishLesson!.id);
      if (!mounted) return;
      setState(() {
        _choiceQuestions = qs;
        _loading = false;
      });
      return;
    }

    switch (widget.skill) {
      case SkillType.math:
        setState(() {
          _choiceQuestions = MathEngine.generateSession(
            tier: _skillTier,
            skillLevel: _skillLevel,
          );
          _loading = false;
        });
      case SkillType.logic:
        final qs = db.isReady
            ? await LogicEngine.generateFromDb(
                db: db,
                tier: _skillTier,
                skillLevel: _skillLevel,
                profileId: _profileId,
              )
            : LogicEngine.generateSession(
                tier: _skillTier,
                skillLevel: _skillLevel,
              );
        if (!mounted) return;
        setState(() {
          _choiceQuestions = qs;
          _loading = false;
        });
      case SkillType.reading:
        final rounds = db.isReady
            ? await WordEngine.generateFromDb(
                db: db,
                tier: _skillTier,
                profileId: _profileId,
              )
            : WordEngine.generateSession(
                tier: _skillTier,
                skillLevel: _skillLevel,
              );
        if (!mounted) return;
        setState(() {
          _wordRounds = rounds;
          _loading = false;
        });
      case SkillType.memory:
        setState(() {
          _memoryRounds = MemoryEngine.generateSession(
            tier: _skillTier,
            skillLevel: _skillLevel,
          );
          _loading = false;
        });
        _startMemoryPreview();
    }
  }

  @override
  void dispose() {
    _memoryTimer?.cancel();
    _autoAdvanceTimer?.cancel();
    super.dispose();
  }

  void _startMemoryPreview() {
    _memoryTimer?.cancel();
    final round = _memoryRounds[_currentIndex];
    setState(() {
      _memoryShowingPattern = true;
      _memoryTappedCorrect = {};
      _memoryWrongCell = null;
      _answered = false;
      _feedbackText = null;
    });
    _memoryTimer = Timer(Duration(milliseconds: round.previewMillis), () {
      if (!mounted) return;
      setState(() {
        _memoryShowingPattern = false;
      });
    });
  }

  void _handleChoiceTap(ChoiceQuestion question, int index) {
    if (_answered) return;
    if (question.id != null) _seenQuestionIds.add(question.id!);
    final isCorrect = index == question.correctIndex;
    HapticFeedback.selectionClick();

    setState(() {
      _selectedOption = index;
      _answered = true;
      _lastCorrect = isCorrect;
      if (isCorrect) {
        _correctCount++;
        _combo++;
        _score += 100 + (_combo > 1 ? (_combo - 1) * 20 : 0);
        _feedbackText = 'Awesome! ${question.explanation}';
      } else {
        _combo = 0;
        _feedbackText = 'Nice try! ${question.explanation}';
      }
    });

    if (isCorrect) {
      _autoAdvanceTimer?.cancel();
      _autoAdvanceTimer = Timer(const Duration(milliseconds: 900), () {
        if (mounted) _nextRound();
      });
    }
  }

  void _handleScrambleLetterTap(ScrambleQuestion q, int tileIndex) {
    if (_answered) return;
    if (_pickedTileIndices.contains(tileIndex)) return;
    HapticFeedback.selectionClick();
    setState(() {
      _pickedTileIndices = [..._pickedTileIndices, tileIndex];
    });
  }

  void _handleScrambleSlotTap(int slotIndex) {
    if (_answered) return;
    if (slotIndex >= _pickedTileIndices.length) return;
    HapticFeedback.selectionClick();
    setState(() {
      final copy = List<int>.from(_pickedTileIndices)..removeAt(slotIndex);
      _pickedTileIndices = copy;
    });
  }

  void _checkScrambleAnswer(ScrambleQuestion q) {
    if (_answered || _pickedTileIndices.length < q.answer.length) return;
    if (q.id != null) _seenQuestionIds.add(q.id!);
    final built = _pickedTileIndices.map((i) => q.scrambledLetters[i]).join();
    final isCorrect = built == q.answer;
    HapticFeedback.mediumImpact();

    setState(() {
      _answered = true;
      _lastCorrect = isCorrect;
      if (isCorrect) {
        _correctCount++;
        _combo++;
        _score += 120 + (_combo > 1 ? (_combo - 1) * 25 : 0);
        _feedbackText = 'Spot on! You spelled ${q.answer}!';
      } else {
        _combo = 0;
        _feedbackText = 'Close! The word is ${q.answer}.';
      }
    });

    if (isCorrect) {
      _autoAdvanceTimer?.cancel();
      _autoAdvanceTimer = Timer(const Duration(milliseconds: 950), () {
        if (mounted) _nextRound();
      });
    }
  }

  void _handleMemoryCellTap(MemoryRound round, int cellIndex) {
    if (_memoryShowingPattern || _answered) return;
    if (_memoryTappedCorrect.contains(cellIndex)) return;

    if (round.targetCells.contains(cellIndex)) {
      HapticFeedback.selectionClick();
      final nextSet = {..._memoryTappedCorrect, cellIndex};
      final allFound = nextSet.length == round.targetCells.length;
      setState(() {
        _memoryTappedCorrect = nextSet;
        if (allFound) {
          _answered = true;
          _lastCorrect = true;
          _correctCount++;
          _combo++;
          _score += 140 + (_combo > 1 ? (_combo - 1) * 30 : 0);
          _feedbackText = 'Perfect memory! You spotted all ${round.targetCells.length} tiles!';
        }
      });
      if (allFound) {
        _autoAdvanceTimer?.cancel();
        _autoAdvanceTimer = Timer(const Duration(milliseconds: 1000), () {
          if (mounted) _nextRound();
        });
      }
    } else {
      HapticFeedback.heavyImpact();
      setState(() {
        _memoryWrongCell = cellIndex;
        _answered = true;
        _lastCorrect = false;
        _combo = 0;
        _feedbackText = 'Good try! The amber tiles show the hidden pattern.';
      });
    }
  }

  Future<void> _nextRound() async {
    _autoAdvanceTimer?.cancel();
    if (_currentIndex + 1 >= _totalRounds) {
      await _finishGame();
      return;
    }
    setState(() {
      _currentIndex++;
      _selectedOption = null;
      _answered = false;
      _lastCorrect = false;
      _feedbackText = null;
      _pickedTileIndices = [];
    });
    if (widget.skill == SkillType.memory) {
      _startMemoryPreview();
    }
  }

  Future<void> _finishGame() async {
    if (_submitting) return;
    _submitting = true;
    final elapsed = DateTime.now().difference(_startedAt).inSeconds.clamp(1, 3600);
    final outcome = await widget.appState.recordGameSession(
      skill: widget.skill,
      score: _score,
      correctCount: _correctCount,
      totalQuestions: _totalRounds,
      durationSeconds: elapsed,
      lessonId: widget.englishLesson?.id,
      seenQuestionIds: _seenQuestionIds,
    );
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => GameResultScreen(
          appState: widget.appState,
          outcome: outcome,
          fromDailySprint: widget.fromDailySprint,
          englishLesson: widget.englishLesson,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final skill = widget.skill;
    final headerTitle = widget.englishLesson?.title ?? skill.gameTitle;
    final progress = _totalRounds == 0 ? 0.0 : (_currentIndex + 1) / _totalRounds;

    if (_loading) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: CircularProgressIndicator(color: skill.primaryColor),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Top Game HUD
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: AppColors.border),
                    ),
                    icon: const Icon(Icons.close_rounded, color: AppColors.textPrimary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                headerTitle,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${_currentIndex + 1} / $_totalRounds',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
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
                            value: progress,
                            minHeight: 10,
                            backgroundColor: AppColors.border,
                            valueColor: AlwaysStoppedAnimation(skill.primaryColor),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (_combo >= 2) ...[
                    StatPill(
                      emoji: '🔥',
                      text: 'x$_combo',
                      backgroundColor: AppColors.streakFlame.withValues(alpha: 0.15),
                      textColor: AppColors.streakFlame,
                    ),
                    const SizedBox(width: 6),
                  ],
                  StatPill(
                    emoji: '⭐',
                    text: '$_score',
                    backgroundColor: AppColors.gold.withValues(alpha: 0.2),
                    textColor: AppColors.goldDark,
                  ),
                ],
              ),
            ),

            // Game Body
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: _buildActiveGameBody(),
              ),
            ),

            // Bottom feedback & Continue bar
            if (_answered) _buildFeedbackBar(skill),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveGameBody() {
    if (widget.englishLesson != null) {
      return _buildChoiceBody(_choiceQuestions[_currentIndex]);
    }
    switch (widget.skill) {
      case SkillType.math:
      case SkillType.logic:
        return _buildChoiceBody(_choiceQuestions[_currentIndex]);
      case SkillType.reading:
        final round = _wordRounds[_currentIndex];
        if (round.isScramble) {
          return _buildScrambleBody(round.scramble!);
        }
        return _buildChoiceBody(round.choice!);
      case SkillType.memory:
        return _buildMemoryBody(_memoryRounds[_currentIndex]);
    }
  }

  Widget _buildChoiceBody(ChoiceQuestion q) {
    final skill = widget.skill;
    final useTwoCol = q.options.every((o) => o.length <= 12);

    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 6),
          // Question Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: AppColors.border, width: 1.5),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: skill.primaryColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    q.badge,
                    style: TextStyle(
                      color: skill.darkColor,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  q.prompt,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (q.visualHeader != null) ...[
                  const SizedBox(height: 18),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                    decoration: BoxDecoration(
                      color: skill.primaryColor.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      q.visualHeader!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 22),

          // Answer Buttons
          if (useTwoCol)
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: q.options.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: 1.85,
              ),
              itemBuilder: (context, idx) => _buildOptionTile(q, idx),
            )
          else
            Column(
              children: [
                for (var idx = 0; idx < q.options.length; idx++) ...[
                  SizedBox(
                    width: double.infinity,
                    height: 62,
                    child: _buildOptionTile(q, idx),
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildOptionTile(ChoiceQuestion q, int idx) {
    Color bg = Colors.white;
    Color border = AppColors.border;
    Color textColor = AppColors.textPrimary;

    if (_answered) {
      if (idx == q.correctIndex) {
        bg = AppColors.success;
        border = AppColors.successDark;
        textColor = Colors.white;
      } else if (idx == _selectedOption) {
        bg = AppColors.error;
        border = AppColors.errorDark;
        textColor = Colors.white;
      }
    }

    return GestureDetector(
      onTap: () => _handleChoiceTap(q, idx),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: border, width: 2),
          boxShadow: [
            BoxShadow(
              color: border.withValues(alpha: 0.7),
              offset: const Offset(0, 3.5),
              blurRadius: 0,
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          q.options[idx],
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: textColor,
          ),
        ),
      ),
    );
  }

  Widget _buildScrambleBody(ScrambleQuestion q) {
    final skill = widget.skill;
    final readyToCheck = _pickedTileIndices.length == q.answer.length;

    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: AppColors.border, width: 1.5),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: skill.primaryColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    q.badge,
                    style: TextStyle(
                      color: skill.darkColor,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(q.emoji, style: const TextStyle(fontSize: 56)),
                const SizedBox(height: 8),
                Text(
                  'Unscramble the letters to build the word!',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Hint: ${q.hint}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 20),

                // Answer letter slots
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: List.generate(q.answer.length, (slotIdx) {
                    final filled = slotIdx < _pickedTileIndices.length;
                    final letter = filled
                        ? q.scrambledLetters[_pickedTileIndices[slotIdx]]
                        : '';
                    Color slotBg = filled
                        ? skill.primaryColor.withValues(alpha: 0.14)
                        : AppColors.background;
                    Color slotBorder =
                        filled ? skill.primaryColor : AppColors.border;
                    if (_answered) {
                      slotBg = _lastCorrect
                          ? AppColors.success
                          : AppColors.error;
                      slotBorder = _lastCorrect
                          ? AppColors.successDark
                          : AppColors.errorDark;
                    }
                    return GestureDetector(
                      onTap: () => _handleScrambleSlotTap(slotIdx),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        width: 44,
                        height: 52,
                        decoration: BoxDecoration(
                          color: slotBg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: slotBorder, width: 2),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          letter,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: _answered
                                ? Colors.white
                                : AppColors.textPrimary,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          // Scrambled Letter Bank
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: List.generate(q.scrambledLetters.length, (tileIdx) {
              final used = _pickedTileIndices.contains(tileIdx);
              return GestureDetector(
                onTap: used ? null : () => _handleScrambleLetterTap(q, tileIdx),
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 150),
                  opacity: used ? 0.25 : 1.0,
                  child: Container(
                    width: 52,
                    height: 56,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: skill.primaryColor, width: 2),
                      boxShadow: used
                          ? null
                          : [
                              BoxShadow(
                                color: skill.primaryColor.withValues(alpha: 0.35),
                                offset: const Offset(0, 4),
                              ),
                            ],
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      q.scrambledLetters[tileIdx],
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: skill.darkColor,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),

          const SizedBox(height: 22),

          if (!_answered)
            Row(
              children: [
                Expanded(
                  child: SprintButton(
                    label: 'Clear',
                    color: Colors.white,
                    shadowColor: AppColors.border,
                    textColor: AppColors.textPrimary,
                    onPressed: _pickedTileIndices.isEmpty
                        ? null
                        : () => setState(() => _pickedTileIndices = []),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: SprintButton(
                    label: 'Check Word',
                    icon: Icons.check_rounded,
                    color: skill.primaryColor,
                    shadowColor: skill.darkColor,
                    onPressed:
                        readyToCheck ? () => _checkScrambleAnswer(q) : null,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildMemoryBody(MemoryRound round) {
    final skill = widget.skill;
    final remaining = round.targetCells.length - _memoryTappedCorrect.length;

    return Column(
      children: [
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.border, width: 1.5),
          ),
          child: Column(
            children: [
              Text(
                round.roundLabel,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: skill.darkColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _memoryShowingPattern
                    ? '👀 Memorize the glowing tiles!'
                    : _answered
                        ? (_lastCorrect ? '🎉 Spot on!' : '💡 Pattern revealed!')
                        : '👆 Tap the $remaining glowing ${remaining == 1 ? "tile" : "tiles"}!',
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Expanded(
          child: Center(
            child: AspectRatio(
              aspectRatio: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: round.gridSize * round.gridSize,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: round.gridSize,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemBuilder: (context, cellIdx) {
                    final isTarget = round.targetCells.contains(cellIdx);
                    final isFound = _memoryTappedCorrect.contains(cellIdx);
                    final isWrong = _memoryWrongCell == cellIdx;

                    Color tileColor = Colors.white;
                    Color borderColor = AppColors.border;
                    Widget? icon;

                    if (_memoryShowingPattern && isTarget) {
                      tileColor = skill.primaryColor;
                      borderColor = skill.darkColor;
                      icon = const Icon(Icons.auto_awesome_rounded,
                          color: Colors.white, size: 28);
                    } else if (isFound) {
                      tileColor = AppColors.success;
                      borderColor = AppColors.successDark;
                      icon = const Icon(Icons.star_rounded,
                          color: Colors.white, size: 30);
                    } else if (isWrong) {
                      tileColor = AppColors.error;
                      borderColor = AppColors.errorDark;
                      icon = const Icon(Icons.close_rounded,
                          color: Colors.white, size: 28);
                    } else if (_answered && isTarget) {
                      // Reveal missed targets in warm gold
                      tileColor = AppColors.gold;
                      borderColor = AppColors.goldDark;
                      icon = const Icon(Icons.auto_awesome_rounded,
                          color: Colors.white, size: 26);
                    }

                    return GestureDetector(
                      onTap: () => _handleMemoryCellTap(round, cellIdx),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: tileColor,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: borderColor, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: borderColor.withValues(alpha: 0.45),
                              offset: const Offset(0, 3.5),
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: icon,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFeedbackBar(SkillType skill) {
    final bg = _lastCorrect
        ? const Color(0xFFECFDF5)
        : const Color(0xFFFEF2F2);
    final accent = _lastCorrect ? AppColors.successDark : AppColors.errorDark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
      decoration: BoxDecoration(
        color: bg,
        border: Border(
          top: BorderSide(
            color: accent.withValues(alpha: 0.25),
            width: 1.5,
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(
                _lastCorrect
                    ? Icons.check_circle_rounded
                    : Icons.lightbulb_rounded,
                color: accent,
                size: 26,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _feedbackText ?? '',
                  style: TextStyle(
                    color: accent,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
          if (!_lastCorrect) ...[
            const SizedBox(height: 12),
            SprintButton(
              label: _currentIndex + 1 >= _totalRounds
                  ? 'See My Results'
                  : 'Next Question',
              color: skill.primaryColor,
              shadowColor: skill.darkColor,
              onPressed: _nextRound,
            ),
          ],
        ],
      ),
    );
  }
}
