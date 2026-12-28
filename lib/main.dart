import 'package:material_ui/material_ui.dart';
import 'screens/home_shell.dart';
import 'screens/onboarding_screen.dart';
import 'services/app_state.dart';
import 'theme/app_theme.dart';
import 'widgets/sparky_mascot.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MindSprintApp());
}

class MindSprintApp extends StatefulWidget {
  final AppState? appState;

  const MindSprintApp({super.key, this.appState});

  @override
  State<MindSprintApp> createState() => _MindSprintAppState();
}

class _MindSprintAppState extends State<MindSprintApp> {
  late final AppState _appState;
  late final bool _ownsState;

  @override
  void initState() {
    super.initState();
    if (widget.appState != null) {
      _appState = widget.appState!;
      _ownsState = false;
    } else {
      _appState = AppState();
      _ownsState = true;
      _appState.init();
    }
  }

  @override
  void dispose() {
    if (_ownsState) {
      _appState.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MindSprint Kids',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: AnimatedBuilder(
        animation: _appState,
        builder: (context, _) {
          if (!_appState.isLoaded) {
            return const Scaffold(
              backgroundColor: AppColors.background,
              body: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SparkyMascot(size: 100, mood: SparkyMood.happy),
                    SizedBox(height: 16),
                    Text(
                      'MindSprint',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          if (_appState.activeProfile == null) {
            return OnboardingScreen(appState: _appState);
          }

          return HomeShell(appState: _appState);
        },
      ),
    );
  }
}
