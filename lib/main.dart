import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'core/app_theme.dart';
import 'firebase_options.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'services/attendance_service.dart';
import 'services/auth_service.dart';
import 'services/schedule_service.dart';
import 'services/settings_service.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final scheduleService = ScheduleService();
  await scheduleService.initialize();

  final attendanceService = AttendanceService();
  await attendanceService.initialize();

  final settingsService = SettingsService();
  final isDarkMode = await settingsService.getDarkMode();

  runApp(
    SmartCampusApp(
      initialDarkMode: isDarkMode,
      settingsService: settingsService,
    ),
  );
}

class SmartCampusApp extends StatefulWidget {
  final bool initialDarkMode;
  final SettingsService settingsService;

  const SmartCampusApp({
    super.key,
    required this.initialDarkMode,
    required this.settingsService,
  });

  @override
  State<SmartCampusApp> createState() => _SmartCampusAppState();
}

class _SmartCampusAppState extends State<SmartCampusApp> {
  final _authService = AuthService();

  late bool _isDarkMode;
  bool _showRegisterScreen = false;

  @override
  void initState() {
    super.initState();
    _isDarkMode = widget.initialDarkMode;
  }

  Future<void> _setDarkMode(bool enabled) async {
    setState(() {
      _isDarkMode = enabled;
    });

    await widget.settingsService.setDarkMode(enabled);
  }

  void _openRegisterScreen() {
    setState(() {
      _showRegisterScreen = true;
    });
  }

  void _openLoginScreen() {
    setState(() {
      _showRegisterScreen = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Campus',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: StreamBuilder<User?>(
        stream: _authService.authStateChanges,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const _LoadingScreen();
          }

          final user = snapshot.data;

          if (user != null) {
            return HomeScreen(
              user: user,
              onLogout: _authService.logout,
              isDarkMode: _isDarkMode,
              onThemeChanged: _setDarkMode,
            );
          }

          if (_showRegisterScreen) {
            return RegisterScreen(
              onLoginTap: _openLoginScreen,
              onRegisterSuccess: _openLoginScreen,
            );
          }

          return LoginScreen(
            onRegisterTap: _openRegisterScreen,
            onLoginSuccess: () {},
          );
        },
      ),
    );
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
