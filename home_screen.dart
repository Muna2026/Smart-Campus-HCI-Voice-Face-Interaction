import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'announcements_screen.dart';
import 'attendance_screen.dart';
import 'face_attendance_screen.dart';
import 'campus_info_screen.dart';
import 'profile_screen.dart';
import 'schedule_screen.dart';

import '../models/voice_command.dart';
import '../widgets/voice_assistant_sheet.dart';

class HomeScreen extends StatefulWidget {
  final User user;
  final VoidCallback onLogout;
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;

  const HomeScreen({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
    required this.user,
    required this.onLogout,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final GlobalKey<AttendanceScreenState> _attendanceKey =
      GlobalKey<AttendanceScreenState>();

  final List<String> _titles = const [
    'SMART CAMPUS',
    'View Schedule',
    'Attendance',
    'Campus News',
    'Current Weather Info',
    'Profile',
  ];

  void _selectTab(int index) {
    setState(() {
      _currentIndex = index;
    });

    if (index == 2) {
      _attendanceKey.currentState?.refreshRecords();
    }
  }

  void _openVoiceAssistant() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return VoiceAssistantSheet(onCommand: _handleVoiceCommand);
      },
    );
  }

  void _handleVoiceCommand(VoiceCommand command) {
    switch (command.type) {
      case VoiceCommandType.openSchedule:
        Navigator.of(context).pop();
        _selectTab(1);
        break;

      case VoiceCommandType.openNews:
        Navigator.of(context).pop();
        _selectTab(3);
        break;

      case VoiceCommandType.openWeather:
        Navigator.of(context).pop();
        _selectTab(4);
        break;

      case VoiceCommandType.stopListening:
        Navigator.of(context).pop();
        break;

      case VoiceCommandType.unknown:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('I did not understand the command. Try again.'),
          ),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_currentIndex]),
        actions: [
          if (_currentIndex == 5)
            IconButton(
              tooltip: 'Sign out',
              icon: const Icon(Icons.logout),
              onPressed: widget.onLogout,
            ),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _HomeTab(
            onScheduleTap: () => _selectTab(1),
            onAttendanceTap: () => _selectTab(2),
            onFaceAttendanceTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const FaceAttendanceScreen()),
              );
            },
            onAnnouncementsTap: () => _selectTab(3),
            onCampusInfoTap: () => _selectTab(4),
          ),
          const ScheduleScreen(),
          AttendanceScreen(key: _attendanceKey),
          const AnnouncementsScreen(),
          const CampusInfoScreen(),
          ProfileScreen(
            user: widget.user,
            onLogout: widget.onLogout,
            isDarkMode: widget.isDarkMode,
            onThemeChanged: widget.onThemeChanged,
          ),
        ],
      ),

      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton(
              onPressed: _openVoiceAssistant,
              tooltip: 'Voice Assistant',
              child: const Icon(Icons.mic),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _selectTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'Schedule',
          ),
          NavigationDestination(
            icon: Icon(Icons.fact_check_outlined),
            selectedIcon: Icon(Icons.fact_check),
            label: 'Attendance',
          ),
          NavigationDestination(
            icon: Icon(Icons.campaign_outlined),
            selectedIcon: Icon(Icons.campaign),
            label: 'News',
          ),
          NavigationDestination(
            icon: Icon(Icons.cloud_outlined),
            selectedIcon: Icon(Icons.cloud),
            label: 'Weather',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class _HomeTab extends StatelessWidget {
  final VoidCallback onScheduleTap;
  final VoidCallback onAttendanceTap;
  final VoidCallback onFaceAttendanceTap;
  final VoidCallback onAnnouncementsTap;
  final VoidCallback onCampusInfoTap;

  const _HomeTab({
    required this.onScheduleTap,
    required this.onAttendanceTap,
    required this.onFaceAttendanceTap,
    required this.onAnnouncementsTap,
    required this.onCampusInfoTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Peace be upon you ... 😊',
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              'Stay organized and connected to your campus.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 8),

            Card(
              color: colorScheme.primary,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    const Icon(
                      Icons.school_rounded,
                      color: Colors.white,
                      size: 42,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        'Everything you need for your campus day in one place.',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Quick access',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            _QuickAccessCard(
              icon: Icons.calendar_month_outlined,
              title: 'View schedule',
              subtitle: 'Manage your classes offline.',
              onTap: onScheduleTap,
            ),
            const SizedBox(height: 12),
            _QuickAccessCard(
              icon: Icons.fact_check_outlined,
              title: 'Attendance',
              subtitle: 'Record student presence and absence.',
              onTap: onAttendanceTap,
            ),

            const SizedBox(height: 12),
            _QuickAccessCard(
              icon: Icons.face_outlined,
              title: 'Face Attendance',
              subtitle: 'Use the camera to detect a face.',
              onTap: onFaceAttendanceTap,
            ),
            const SizedBox(height: 12),
            _QuickAccessCard(
              icon: Icons.campaign_outlined,
              title: 'Campus News',
              subtitle: 'Follow live announcements.',
              onTap: onAnnouncementsTap,
            ),
            const SizedBox(height: 12),
            _QuickAccessCard(
              icon: Icons.cloud_outlined,
              title: 'Current Weather Info',
              subtitle: 'Check the latest campus weather.',
              onTap: onCampusInfoTap,
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickAccessCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickAccessCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        leading: CircleAvatar(child: Icon(icon)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 18),
        onTap: onTap,
      ),
    );
  }
}
