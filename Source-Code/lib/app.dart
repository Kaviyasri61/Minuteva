import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'features/actions/presentation/screens/action_items_screen.dart';
import 'features/dashboard/presentation/screens/dashboard_screen.dart';
import 'features/meetings/data/meetings_repository.dart';
import 'features/meetings/presentation/meetings_controller.dart';
import 'features/meetings/presentation/screens/meetings_list_screen.dart';
import 'features/settings/presentation/screens/settings_screen.dart';

class MinutevaApp extends StatefulWidget {
  const MinutevaApp({super.key});

  @override
  State<MinutevaApp> createState() => _MinutevaAppState();
}

class _MinutevaAppState extends State<MinutevaApp> {
  late final MeetingsController _meetingsController;

  ThemeMode _themeMode = ThemeMode.system;
  String _communityName = 'Oakwood Community Association';
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _meetingsController = MeetingsController(MeetingsRepository());
    _meetingsController.initialize();
    _loadPreferences();
  }

  @override
  void dispose() {
    _meetingsController.dispose();
    super.dispose();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final savedName = prefs.getString(AppConstants.communityNameKey);
    final savedTheme = prefs.getString(AppConstants.themeModeKey);

    if (!mounted) return;
    setState(() {
      if (savedName != null && savedName.isNotEmpty) {
        _communityName = savedName;
      }
      if (savedTheme == ThemeMode.light.name) {
        _themeMode = ThemeMode.light;
      } else if (savedTheme == ThemeMode.dark.name) {
        _themeMode = ThemeMode.dark;
      } else {
        _themeMode = ThemeMode.system;
      }
    });
  }

  Future<void> _updateThemeMode(ThemeMode mode) async {
    setState(() => _themeMode = mode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.themeModeKey, mode.name);
  }

  Future<void> _updateCommunityName(String name) async {
    setState(() => _communityName = name);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.communityNameKey, name);
  }

  @override
  Widget build(BuildContext context) {
    final destinations = <Widget>[
      DashboardScreen(
        controller: _meetingsController,
        communityName: _communityName,
        onViewAllMeetings: () => setState(() => _selectedIndex = 1),
        onViewActions: () => setState(() => _selectedIndex = 2),
      ),
      MeetingsListScreen(controller: _meetingsController),
      ActionItemsScreen(controller: _meetingsController),
      SettingsScreen(
        controller: _meetingsController,
        themeMode: _themeMode,
        communityName: _communityName,
        onThemeModeChanged: _updateThemeMode,
        onCommunityNameChanged: _updateCommunityName,
      ),
    ];

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: Scaffold(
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
              icon: Icon(Icons.task_alt_outlined),
              selectedIcon: Icon(Icons.task_alt),
              label: 'Actions',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}
