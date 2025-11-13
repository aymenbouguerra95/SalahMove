// lib/features/tasks/presentation/screens/main_navigation.dart
import 'package:daily_sport_app/features/tasks/presentation/screens/home_screen.dart';
import 'package:daily_sport_app/features/profile/presentation/screens/profile_screen.dart';
import 'package:daily_sport_app/features/ranking/presentation/screens/ranking_screen.dart';
import 'package:daily_sport_app/features/achievements/presentation/screens/achievements_screen.dart';
import 'package:flutter/material.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const RankingScreen(),
    const AchievementsScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: const Color(0xFF2E7D32),
          unselectedItemColor: Colors.grey.shade600,
          selectedFontSize: 12,
          unselectedFontSize: 11,
          elevation: 0,
          items: [
            BottomNavigationBarItem(
              icon: _buildNavIcon(Icons.home_outlined, 0),
              activeIcon: _buildNavIcon(Icons.home, 0, isActive: true),
              label: 'الرئيسية',
            ),
            BottomNavigationBarItem(
              icon: _buildNavIcon(Icons.leaderboard_outlined, 1),
              activeIcon: _buildNavIcon(Icons.leaderboard, 1, isActive: true),
              label: 'الترتيب',
            ),
            BottomNavigationBarItem(
              icon: _buildNavIcon(Icons.emoji_events_outlined, 2),
              activeIcon: _buildNavIcon(Icons.emoji_events, 2, isActive: true),
              label: 'الإنجازات',
            ),
            BottomNavigationBarItem(
              icon: _buildNavIcon(Icons.person_outline, 3),
              activeIcon: _buildNavIcon(Icons.person, 3, isActive: true),
              label: 'الملف الشخصي',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavIcon(IconData icon, int index, {bool isActive = false}) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: isActive
            ? const Color(0xFF2E7D32).withOpacity(0.1)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        icon,
        size: 26,
      ),
    );
  }
}