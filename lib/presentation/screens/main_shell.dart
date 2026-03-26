import 'package:flutter/material.dart';
import 'home/feed_screen.dart';
import 'leaderboard/leaderboard_screen.dart';
import 'saved/saved_screen.dart';
import 'profile/profile_screen.dart';
import 'analytics/analytics_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    FeedScreen(),
    LeaderboardScreen(),
    SavedScreen(),
    ProfileScreen(),
    AnalyticsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF12121E),
          border: Border(
            top: BorderSide(color: Colors.white.withOpacity(0.07), width: 1),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) {
            setState(() => _currentIndex = index);
          },
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          indicatorColor: Colors.transparent,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: [
            NavigationDestination(
              icon: Icon(Icons.home_outlined,
                  color: _currentIndex == 0 ? Colors.white : Colors.white38),
              selectedIcon: const Icon(Icons.home_rounded, color: Colors.white),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.emoji_events_outlined,
                  color: _currentIndex == 1 ? Colors.white : Colors.white38),
              selectedIcon: const Icon(Icons.emoji_events, color: Colors.white),
              label: 'Leaderboard',
            ),
            NavigationDestination(
              icon: Icon(Icons.bookmark_border_rounded,
                  color: _currentIndex == 2 ? Colors.white : Colors.white38),
              selectedIcon: const Icon(Icons.bookmark_rounded, color: Colors.white),
              label: 'Saved',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded,
                  color: _currentIndex == 3 ? Colors.white : Colors.white38),
              selectedIcon: const Icon(Icons.person_rounded, color: Colors.white),
              label: 'Profile',
            ),
            NavigationDestination(
              icon: Icon(Icons.bar_chart_rounded,
                  color: _currentIndex == 4 ? Colors.white : Colors.white38),
              selectedIcon: const Icon(Icons.bar_chart_rounded, color: Colors.white),
              label: 'Insights',
            ),
          ],
        ),
      ),
    );
  }
}
