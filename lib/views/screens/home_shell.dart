import 'package:flutter/material.dart';

import '../widgets/app_drawer.dart';
import 'profile_screen.dart';
import 'saved_words_screen.dart';
import 'search_screen.dart';

/// Tela principal com abas inferiores e menu lateral.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const _titles = ['Buscar palavra', 'Meu Vocabulário', 'Perfil'];

  void _selectTab(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_titles[_index])),
      drawer: AppDrawer(currentTab: _index, onSelectTab: _selectTab),
      // IndexedStack mantém o estado de cada aba ao alternar.
      body: IndexedStack(
        index: _index,
        children: [
          const SearchScreen(),
          SavedWordsScreen(onGoToSearch: () => _selectTab(0)),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _selectTab,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.search), label: 'Buscar'),
          NavigationDestination(
            icon: Icon(Icons.bookmarks_outlined),
            selectedIcon: Icon(Icons.bookmarks),
            label: 'Vocabulário',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}
