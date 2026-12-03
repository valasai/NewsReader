import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_strings.dart';
import '../providers/app_state.dart';
import 'about_screen.dart';
import 'bookmarks_screen.dart';
import 'feed_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final lang = state.language;
    final fontFamily = AppStrings.fontFamilyFor(lang);

    const screens = [
      FeedScreen(),
      BookmarksScreen(),
      AboutScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppStrings.appTitle(lang),
          style: TextStyle(fontFamily: fontFamily),
        ),
        actions: [
          PopupMenuButton<String>(
            onSelected: state.setLanguage,
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'sd', child: Text('سنڌي')),
              PopupMenuItem(value: 'ur', child: Text('اردو')),
              PopupMenuItem(value: 'en', child: Text('English')),
            ],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Center(
                child: Text(
                  lang == 'sd'
                      ? 'سنڌي'
                      : lang == 'en'
                          ? 'English'
                          : 'اردو',
                  style: TextStyle(
                    fontFamily: fontFamily,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.newspaper),
            label: AppStrings.tabFeed(lang),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.bookmark),
            label: AppStrings.tabBookmarks(lang),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.info_outline),
            label: AppStrings.tabAbout(lang),
          ),
        ],
      ),
    );
  }
}
