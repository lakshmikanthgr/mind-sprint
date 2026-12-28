import 'package:material_ui/material_ui.dart';
import '../models/kid_profile.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/sparky_mascot.dart';
import '../widgets/sprint_widgets.dart';

class OnboardingScreen extends StatefulWidget {
  final AppState appState;
  final KidProfile? editingProfile;
  final bool isModal;

  const OnboardingScreen({
    super.key,
    required this.appState,
    this.editingProfile,
    this.isModal = false,
  });

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final TextEditingController _nameController;
  late SkillTier _selectedTier;
  late String _selectedAvatarId;
  bool _saving = false;

  bool get _isEditing => widget.editingProfile != null;

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: widget.editingProfile?.name ?? '');
    _selectedTier =
        widget.editingProfile?.startingTier ?? SkillTier.explorer;
    _selectedAvatarId =
        widget.editingProfile?.avatarId ?? KidAvatar.all.first.id;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _nameController.text.trim();
    if (name.isEmpty || _saving) return;
    setState(() => _saving = true);

    if (_isEditing) {
      await widget.appState.updateProfile(
        profileId: widget.editingProfile!.id,
        name: name,
        startingTier: _selectedTier,
        avatarId: _selectedAvatarId,
      );
    } else {
      await widget.appState.addProfile(
        name: name,
        startingTier: _selectedTier,
        avatarId: _selectedAvatarId,
      );
    }

    if (mounted && widget.isModal) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final canSubmit = _nameController.text.trim().isNotEmpty && !_saving;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: widget.isModal
          ? AppBar(
              title: Text(_isEditing ? 'Edit Kid Profile' : 'Add Kid Profile'),
            )
          : null,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!widget.isModal) ...[
                Center(
                  child: Column(
                    children: [
                      const SparkyMascot(size: 100, mood: SparkyMood.excited),
                      const SizedBox(height: 10),
                      Text(
                        'Welcome to MindSprint!',
                        style: Theme.of(context).textTheme.displaySmall?.copyWith(
                              fontSize: 28,
                            ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Daily 5-minute brain workouts that grow at your own pace.',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // Name Input
              Text(
                "What's the player's name?",
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  hintText: 'e.g., Maya, Leo, Sam...',
                  prefixIcon: Icon(Icons.face_rounded, color: AppColors.primary),
                ),
              ),
              const SizedBox(height: 22),

              // Avatar Picker
              Text(
                'Pick a buddy avatar',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: KidAvatar.all.map((avatar) {
                  final isSelected = avatar.id == _selectedAvatarId;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedAvatarId = avatar.id),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AvatarBadge(
                          avatar: avatar,
                          size: 58,
                          selected: isSelected,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          avatar.label,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight:
                                isSelected ? FontWeight.w800 : FontWeight.w600,
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // Starting Level Selector (Tiers 1–4)
              Text(
                'Choose a Starting Level',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              const Text(
                'Math, English, Memory & Logic will each adapt independently as they play!',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 12),

              ...SkillTier.values.map((tier) {
                final selected = tier == _selectedTier;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedTier = tier),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: selected ? AppColors.surfaceTint : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: selected ? AppColors.primary : AppColors.border,
                          width: selected ? 2.2 : 1.5,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppColors.primary.withValues(alpha: 0.14)
                                  : AppColors.background,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              tier.emoji,
                              style: const TextStyle(fontSize: 24),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tier.badgeLabel,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 15,
                                    color: selected
                                        ? AppColors.primaryDark
                                        : AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  tier.description,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                    height: 1.3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            selected
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked_rounded,
                            color: selected
                                ? AppColors.primary
                                : AppColors.border,
                            size: 24,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),

              const SizedBox(height: 18),
              SprintButton(
                label: _isEditing
                    ? 'Save Changes'
                    : "Let's Start Sprinting!",
                icon: Icons.bolt_rounded,
                onPressed: canSubmit ? _submit : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
