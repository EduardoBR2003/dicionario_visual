import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../../viewmodels/auth_viewmodel.dart';

/// Navegação lateral do aplicativo.
class AppDrawer extends StatelessWidget {
  final int currentTab;
  final ValueChanged<int> onSelectTab;

  const AppDrawer({
    super.key,
    required this.currentTab,
    required this.onSelectTab,
  });

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final scheme = Theme.of(context).colorScheme;

    void selectTab(int index) {
      Navigator.pop(context);
      onSelectTab(index);
    }

    return NavigationDrawer(
      selectedIndex: currentTab,
      onDestinationSelected: selectTab,
      children: [
        UserAccountsDrawerHeader(
          decoration: BoxDecoration(color: scheme.primaryContainer),
          currentAccountPicture: CircleAvatar(
            backgroundColor: scheme.primary,
            child: Text(
              auth.displayName.substring(0, 1).toUpperCase(),
              style: TextStyle(fontSize: 28, color: scheme.onPrimary),
            ),
          ),
          accountName: Text(
            auth.displayName,
            style: TextStyle(color: scheme.onPrimaryContainer),
          ),
          accountEmail: Text(
            auth.isGuest
                ? 'Modo visitante (dados locais)'
                : auth.user?.email ?? '',
            style: TextStyle(color: scheme.onPrimaryContainer),
          ),
        ),
        const NavigationDrawerDestination(
          icon: Icon(Icons.search),
          label: Text('Buscar'),
        ),
        const NavigationDrawerDestination(
          icon: Icon(Icons.bookmarks_outlined),
          selectedIcon: Icon(Icons.bookmarks),
          label: Text('Meu Vocabulário'),
        ),
        const NavigationDrawerDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: Text('Perfil'),
        ),
        const Divider(indent: 28, endIndent: 28),
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 28),
          leading: const Icon(Icons.info_outline),
          title: const Text('Sobre e créditos'),
          onTap: () {
            Navigator.pop(context);
            Navigator.pushNamed(context, AppRoutes.about);
          },
        ),
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 28),
          leading: const Icon(Icons.logout),
          title: const Text('Sair'),
          onTap: () {
            Navigator.pop(context);
            context.read<AuthViewModel>().signOut();
          },
        ),
      ],
    );
  }
}
