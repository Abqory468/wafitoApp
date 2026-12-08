import 'package:flutter/material.dart';

import '../../core/theme/wafito_theme.dart';
import 'home_page.dart';
import 'search_page.dart';
import 'watchlist_page.dart';

class MainShellPage extends StatefulWidget {
  const MainShellPage({super.key});

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  int _currentIndex = 0;

  static const List<Widget> _pages = [
    HomePage(),
    SearchPage(),
    WatchlistPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined, color: WafitoColors.textSecondary),
            selectedIcon: Icon(Icons.explore_rounded, color: WafitoColors.primary),
            label: 'Discover',
          ),
          NavigationDestination(
            icon: Icon(Icons.search_rounded, color: WafitoColors.textSecondary),
            selectedIcon: Icon(Icons.search_rounded, color: WafitoColors.primary),
            label: 'Search',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmarks_outlined, color: WafitoColors.textSecondary),
            selectedIcon: Icon(Icons.bookmarks_rounded, color: WafitoColors.primary),
            label: 'Watch Party',
          ),
        ],
      ),
    );
  }
}
