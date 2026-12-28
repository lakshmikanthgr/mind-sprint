import 'dart:math';
import 'package:material_ui/material_ui.dart';
import '../models/kid_profile.dart';
import '../models/skill_type.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/sprint_widgets.dart';
import 'onboarding_screen.dart';

class ParentTab extends StatefulWidget {
  final AppState appState;

  const ParentTab({super.key, required this.appState});

  @override
  State<ParentTab> createState() => _ParentTabState();
}

class _ParentTabState extends State<ParentTab> {
  bool _unlocked = false;
  late int _factorA;
  late int _factorB;
  final TextEditingController _gateController = TextEditingController();
  String? _gateError;

  @override
  void initState() {
    super.initState();
    _newGateChallenge();
  }

  @override
  void dispose() {
    _gateController.dispose();
    super.dispose();
  }

  void _newGateChallenge() {
    final rng = Random();
    _factorA = 12 + rng.nextInt(7); // 12..18
    _factorB = 4 + rng.nextInt(5); // 4..8
    _gateController.clear();
    _gateError = null;
  }

  void _verifyGate() {
    final entered = int.tryParse(_gateController.text.trim());
    if (entered == _factorA * _factorB) {
      setState(() {
        _unlocked = true;
        _gateError = null;
      });
    } else {
      setState(() {
        _gateError = 'Not quite — try again or tap refresh for a new question.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_unlocked) {
      return _buildParentGate(context);
    }
    return _buildParentDashboard(context);
  }

  Widget _buildParentGate(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 420),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: AppColors.border, width: 1.5),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.surfaceTint,
                  borderRadius: BorderRadius.circular(20),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.shield_outlined,
                  size: 34,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Parent Area',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 6),
              const Text(
                'Solve this quick grown-up math check to view progress insights and manage profiles.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 18),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '$_factorA × $_factorB = ?',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: () => setState(_newGateChallenge),
                      tooltip: 'New question',
                      icon: const Icon(Icons.refresh_rounded,
                          color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _gateController,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                onSubmitted: (_) => _verifyGate(),
                decoration: InputDecoration(
                  hintText: 'Enter answer',
                  errorText: _gateError,
                ),
              ),
              const SizedBox(height: 16),
              SprintButton(
                label: 'Unlock Parent Dashboard',
                icon: Icons.lock_open_rounded,
                onPressed: _verifyGate,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildParentDashboard(BuildContext context) {
    final profile = widget.appState.activeProfile!;
    final profiles = widget.appState.profiles;
    final avgAccPct = (profile.averageAccuracy * 100).round();

    // Find strongest & growth-opportunity skill
    SkillType strongest = SkillType.math;
    SkillType focusArea = SkillType.math;
    for (final s in SkillType.values) {
      if ((profile.skillScores[s] ?? 0) > (profile.skillScores[strongest] ?? 0)) {
        strongest = s;
      }
      if ((profile.skillScores[s] ?? 0) < (profile.skillScores[focusArea] ?? 0)) {
        focusArea = s;
      }
    }

    final totalMinutes = (profile.recentSessions
                .fold<int>(0, (sum, r) => sum + r.durationSeconds) /
            60)
        .ceil();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with Lock button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Parent Summary',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const Text(
                    'Offline-only • Stored privately on this device',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    _unlocked = false;
                    _newGateChallenge();
                  });
                },
                icon: const Icon(Icons.lock_rounded, size: 18),
                label: const Text('Lock'),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Multi-Kid Profile Switcher
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.border, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Kid Profiles (${profiles.length})',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => OnboardingScreen(
                              appState: widget.appState,
                              isModal: true,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
                      label: const Text('Add Kid'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: profiles.map((p) {
                    final selected = p.id == profile.id;
                    return GestureDetector(
                      onTap: () => widget.appState.switchProfile(p.id),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.surfaceTint
                              : AppColors.background,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color:
                                selected ? AppColors.primary : AppColors.border,
                            width: selected ? 2 : 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AvatarBadge(avatar: p.avatar, size: 32),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  p.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13,
                                  ),
                                ),
                                Text(
                                  '${p.overallTier.emoji} ${p.overallTier.badgeLabel}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Summary KPI Row
          Row(
            children: [
              Expanded(
                child: _SummaryBox(
                  label: 'Games',
                  value: '${profile.totalGamesPlayed}',
                  icon: Icons.videogame_asset_rounded,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SummaryBox(
                  label: 'Avg Accuracy',
                  value: profile.totalGamesPlayed == 0 ? '—' : '$avgAccPct%',
                  icon: Icons.track_changes_rounded,
                  color: AppColors.success,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SummaryBox(
                  label: 'Play Time',
                  value: '${totalMinutes}m',
                  icon: Icons.timer_rounded,
                  color: AppColors.goldDark,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Learning Insights Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.border, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${profile.name}'s Learning Snapshot",
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 10),
                if (profile.totalGamesPlayed == 0)
                  const Text(
                    'Complete a few brain sprints to unlock personalized skill insights and accuracy trends.',
                    style: TextStyle(color: AppColors.textSecondary),
                  )
                else ...[
                  _InsightRow(
                    emoji: '🌟',
                    text:
                        'Strongest pillar: ${strongest.fullLabel} (${profile.skillScores[strongest]} pts)',
                  ),
                  const SizedBox(height: 6),
                  _InsightRow(
                    emoji: '🎯',
                    text:
                        'Great next practice: ${focusArea.gameTitle} (${focusArea.fullLabel})',
                  ),
                  const SizedBox(height: 6),
                  _InsightRow(
                    emoji: '📚',
                    text:
                        'English Lessons completed: ${profile.completedLessons.length} of 12',
                  ),
                ],
                const Divider(height: 24, color: AppColors.border),
                ...SkillType.values.map((skill) {
                  final acc = profile.accuracyForSkill(skill);
                  final count = profile.recentSessions
                      .where((s) => s.skill == skill)
                      .length;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        Text(skill.emoji, style: const TextStyle(fontSize: 18)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                skill.fullLabel,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                count == 0
                                    ? 'Not played yet'
                                    : '$count ${count == 1 ? "session" : "sessions"} • ${(acc * 100).round()}% accuracy',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: skill.primaryColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            profile.tierForSkill(skill).shortLabel,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                              color: skill.darkColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Per-Skill Level & Profile Controls (Option B)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.border, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Per-Skill Difficulty Levels',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Each skill adapts automatically as they play, or tap any level below to adjust manually:',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                ...SkillType.values.map((skill) {
                  final currentTier = profile.tierForSkill(skill);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${skill.emoji} ${skill.fullLabel}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              currentTier.badgeLabel,
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 12,
                                color: skill.darkColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: SkillTier.values.map((tier) {
                            final selected = tier == currentTier;
                            return Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: GestureDetector(
                                  onTap: () {
                                    widget.appState.setSkillTier(
                                      profileId: profile.id,
                                      skill: skill,
                                      tier: tier,
                                    );
                                  },
                                  child: Container(
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 8),
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? skill.primaryColor
                                          : AppColors.background,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: selected
                                            ? skill.darkColor
                                            : AppColors.border,
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      '${tier.emoji} L${tier.tierNumber}',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 12,
                                        color: selected
                                            ? Colors.white
                                            : AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => OnboardingScreen(
                              appState: widget.appState,
                              editingProfile: profile,
                              isModal: true,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.edit_rounded, size: 18),
                      label: const Text('Edit Profile'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _confirmReset(context, profile),
                      icon: const Icon(Icons.restart_alt_rounded, size: 18),
                      label: const Text('Reset Progress'),
                    ),
                    if (profiles.length > 1)
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.error,
                        ),
                        onPressed: () => _confirmDelete(context, profile),
                        icon: const Icon(Icons.delete_outline_rounded, size: 18),
                        label: const Text('Delete'),
                      ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Recent Session History
          if (profile.recentSessions.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.border, width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Recent Activity',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...profile.recentSessions.take(8).map((s) {
                    final pct = (s.accuracy * 100).round();
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: s.skill.primaryColor.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            alignment: Alignment.center,
                            child: Text(s.skill.emoji,
                                style: const TextStyle(fontSize: 18)),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.skill.gameTitle,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  '${s.correctCount}/${s.totalQuestions} right ($pct%) • ${s.durationSeconds}s',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '⭐' * s.stars,
                            style: const TextStyle(fontSize: 13),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context, KidProfile profile) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Reset ${profile.name}\'s progress?'),
        content: const Text(
          'This will reset XP, streak, badges, and game scores back to the beginning.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await widget.appState.resetProfileProgress(profile.id);
    }
  }

  Future<void> _confirmDelete(BuildContext context, KidProfile profile) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete ${profile.name}?'),
        content: const Text('This permanently removes this kid profile from this device.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await widget.appState.deleteProfile(profile.id);
    }
  }
}

class _SummaryBox extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryBox({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border, width: 1.5),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _InsightRow extends StatelessWidget {
  final String emoji;
  final String text;
  const _InsightRow({required this.emoji, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(emoji, style: const TextStyle(fontSize: 18)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
