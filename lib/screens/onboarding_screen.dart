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
  late int _selectedAge;
  late String _selectedAvatarId;
  bool _saving = false;

  bool get _isEditing => widget.editingProfile != null;

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: widget.editingProfile?.name ?? '');
    _selectedAge = widget.editingProfile?.age ?? 8;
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
        age: _selectedAge,
        avatarId: _selectedAvatarId,
      );
    } else {
      await widget.appState.addProfile(
        name: name,
        age: _selectedAge,
        avatarId: _selectedAvatarId,
      );
    }

    if (mounted && widget.isModal) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ageBand = AgeBandMeta.fromAge(_selectedAge);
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
                        'Daily 5-minute brain workouts for curious kids.',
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
                "What's the explorer's name?",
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

              // Age Selector (3-12)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Select Age (3–12)',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Age $_selectedAge • ${ageBand.title}',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: List.generate(10, (i) {
                  final age = 3 + i;
                  final selected = age == _selectedAge;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedAge = age),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 140),
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: selected ? AppColors.primary : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selected ? AppColors.primaryDark : AppColors.border,
                          width: 1.5,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '$age',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                          color: selected ? Colors.white : AppColors.textPrimary,
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 14),

              // Adaptive Tier Preview Banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceTint,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.2),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.auto_awesome_rounded,
                      color: AppColors.primary,
                      size: 26,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${ageBand.title} Track (${ageBand.ageRange})',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryDark,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            ageBand.description,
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

              const SizedBox(height: 26),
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
