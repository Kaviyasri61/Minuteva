import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'features/actions/presentation/screens/action_items_screen.dart';
import 'features/auth/presentation/auth_controller.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/auth/presentation/screens/profile_screen.dart';
import 'features/dashboard/presentation/screens/dashboard_screen.dart';
import 'features/meetings/data/meetings_repository.dart';
import 'features/meetings/presentation/meetings_controller.dart';
import 'features/meetings/presentation/screens/meetings_list_screen.dart';
import 'features/meetings/presentation/screens/upcoming_meetings_screen.dart';
import 'features/onboarding/presentation/screens/onboarding_screen.dart';
import 'features/onboarding/presentation/screens/splash_screen.dart';

class MinutevaApp extends StatefulWidget {
  const MinutevaApp({super.key});

  @override
  State<MinutevaApp> createState() => _MinutevaAppState();
}

class _MinutevaAppState extends State<MinutevaApp> {
  late final MeetingsController _meetingsController;
  late final AuthController _authController;

  ThemeMode _themeMode = ThemeMode.system;
  int _selectedIndex = 0;
  bool _showSplash = true;
  bool _onboardingDone = false;

  @override
  void initState() {
    super.initState();
    _meetingsController = MeetingsController(MeetingsRepository());
    _authController = AuthController();
    _meetingsController.initialize();
    _authController.initialize();
    _loadPreferences();
  }

  @override
  void dispose() {
    _meetingsController.dispose();
    _authController.dispose();
    super.dispose();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final savedTheme = prefs.getString(AppConstants.themeModeKey);
    final onboardingDone = prefs.getBool(AppConstants.onboardingDoneKey) ?? false;

    if (!mounted) return;
    setState(() {
      _onboardingDone = onboardingDone;
      if (savedTheme == ThemeMode.light.name) {
        _themeMode = ThemeMode.light;
      } else if (savedTheme == ThemeMode.dark.name) {
        _themeMode = ThemeMode.dark;
      } else {
        _themeMode = ThemeMode.system;
      }
    });
  }

  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.onboardingDoneKey, true);
    if (!mounted) return;
    setState(() => _onboardingDone = true);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: _buildHome(),
    );
  }

  Widget _buildHome() {
    if (_showSplash) {
      return SplashScreen(
        onFinished: () => setState(() => _showSplash = false),
      );
    }

    if (!_onboardingDone) {
      return OnboardingScreen(onComplete: _completeOnboarding);
    }

    return AnimatedBuilder(
      animation: _authController,
      builder: (context, _) {
        if (!_authController.isAuthenticated) {
          return LoginScreen(authController: _authController);
        }

        final user = _authController.currentUser!;
        final destinations = <Widget>[
          DashboardScreen(
            controller: _meetingsController,
            communityName: user.communityName,
            onViewAllMeetings: () => setState(() => _selectedIndex = 1),
            onViewActions: () => setState(() => _selectedIndex = 3),
          ),
          MeetingsListScreen(
            controller: _meetingsController,
            isSecretary: user.isSecretary,
          ),
          UpcomingMeetingsScreen(isSecretary: user.isSecretary),
          ActionItemsScreen(controller: _meetingsController),
          ProfileScreen(authController: _authController),
        ];

        return Scaffold(
          body: IndexedStack(index: _selectedIndex, children: destinations),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (index) => setState(() => _selectedIndex = index),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.dashboard_outlined),
                selectedIcon: Icon(Icons.dashboard),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.event_note_outlined),
                selectedIcon: Icon(Icons.event_note),
                label: 'Minutes',
              ),
              NavigationDestination(
                icon: Icon(Icons.calendar_month_outlined),
                selectedIcon: Icon(Icons.calendar_month),
                label: 'Upcoming',
              ),
              NavigationDestination(
                icon: Icon(Icons.task_alt_outlined),
                selectedIcon: Icon(Icons.task_alt),
                label: 'Actions',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'Profile',
              ),
            ],
          ),
        );
      },
    );
  }
}
