import 'package:material_ui/material_ui.dart';
import '../models/kid_profile.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/sprint_widgets.dart';
import 'games_tab.dart';
import 'onboarding_screen.dart';
import 'parent_tab.dart';
import 'progress_tab.dart';
import 'today_tab.dart';

class HomeShell extends StatefulWidget {
  final AppState appState;

  const HomeShell({super.key, required this.appState});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tabIndex = 0;

  void _openProfileSwitcher(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetCtx) {
        final profiles = widget.appState.profiles;
        final activeId = widget.appState.activeProfile?.id;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Who is playing?',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                ...profiles.map((p) {
                  final selected = p.id == activeId;
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    tileColor: selected ? AppColors.surfaceTint : null,
                    leading: AvatarBadge(
                      avatar: p.avatar,
                      size: 46,
                      selected: selected,
                    ),
                    title: Text(
                      p.name,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    subtitle: Text(
                      '${p.overallTier.emoji} ${p.overallTier.badgeLabel} • XP Lv ${p.level}',
                    ),
                    trailing: selected
                        ? const Icon(Icons.check_circle_rounded,
                            color: AppColors.primary)
                        : null,
                    onTap: () {
                      widget.appState.switchProfile(p.id);
                      Navigator.of(sheetCtx).pop();
                    },
                  );
                }),
                const SizedBox(height: 12),
                SprintButton(
                  label: 'Add Another Kid Profile',
                  icon: Icons.person_add_alt_1_rounded,
                  onPressed: () {
                    Navigator.of(sheetCtx).pop();
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => OnboardingScreen(
                          appState: widget.appState,
                          isModal: true,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = widget.appState.activeProfile!;

    final tabs = [
      TodayTab(appState: widget.appState),
      GamesTab(appState: widget.appState),
      ProgressTab(appState: widget.appState),
      ParentTab(appState: widget.appState),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        toolbarHeight: 68,
        titleSpacing: 16,
        title: GestureDetector(
          onTap: () => _openProfileSwitcher(context),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AvatarBadge(avatar: profile.avatar, size: 42),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        profile.name,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 20,
                        color: AppColors.textSecondary,
                      ),
                    ],
                  ),
                  Text(
                    '${profile.overallTier.emoji} ${profile.overallTier.badgeLabel}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          StatPill(
            emoji: '🔥',
            text: '${profile.streakDays}',
            backgroundColor: AppColors.streakFlame.withValues(alpha: 0.14),
            textColor: AppColors.streakFlame,
          ),
          const SizedBox(width: 8),
          StatPill(
            emoji: '⚡',
            text: '${profile.xp} XP',
            backgroundColor: AppColors.gold.withValues(alpha: 0.2),
            textColor: AppColors.goldDark,
          ),
          const SizedBox(width: 14),
        ],
      ),
      body: IndexedStack(
        index: _tabIndex,
        children: tabs,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(color: AppColors.border, width: 1.5),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _tabIndex,
          onDestinationSelected: (idx) => setState(() => _tabIndex = idx),
          backgroundColor: Colors.white,
          indicatorColor: AppColors.surfaceTint,
          height: 68,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.bolt_outlined),
              selectedIcon: Icon(Icons.bolt_rounded, color: AppColors.primary),
              label: 'Today',
            ),
            NavigationDestination(
              icon: Icon(Icons.extension_outlined),
              selectedIcon:
                  Icon(Icons.extension_rounded, color: AppColors.primary),
              label: 'Games',
            ),
            NavigationDestination(
              icon: Icon(Icons.emoji_events_outlined),
              selectedIcon:
                  Icon(Icons.emoji_events_rounded, color: AppColors.primary),
              label: 'Progress',
            ),
            NavigationDestination(
              icon: Icon(Icons.shield_outlined),
              selectedIcon:
                  Icon(Icons.shield_rounded, color: AppColors.primary),
              label: 'Parents',
            ),
          ],
        ),
      ),
    );
  }
}
