import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/favorites_provider.dart';
import '../providers/language_provider.dart';
import 'favorites_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'universities_screen.dart';

// Главный экран с нижней навигацией: четыре вкладки.
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    // watch: число в значке обновляется сразу, как только меняется избранное
    // (в том числе на экране деталей) - это и есть синхронизация в реальном времени.
    final count = context.watch<FavoritesProvider>().count;
    // Тексты на выбранном языке.
    final s = context.watch<LanguageProvider>().strings;

    return Scaffold(
      // IndexedStack хранит все вкладки живыми: прокрутка и состояние не сбрасываются.
      body: IndexedStack(
        index: _index,
        children: const [
          HomeScreen(),
          UniversitiesScreen(),
          FavoritesScreen(),
          ProfileScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: s.tabHome,
          ),
          NavigationDestination(
            key: const Key('universities_button'),
            icon: const Icon(Icons.school_outlined),
            selectedIcon: const Icon(Icons.school),
            label: s.tabUniversities,
          ),
          NavigationDestination(
            key: const Key('favorites_button'),
            icon: Badge(
              isLabelVisible: count > 0,
              label: Text('$count'),
              child: const Icon(Icons.favorite_border),
            ),
            selectedIcon: Badge(
              isLabelVisible: count > 0,
              label: Text('$count'),
              child: const Icon(Icons.favorite),
            ),
            label: s.tabFavorites,
          ),
          NavigationDestination(
            key: const Key('profile_button'),
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: s.tabProfile,
          ),
        ],
      ),
    );
  }
}
