import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/app_localizations.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    // El shell se reconstruye cuando cambia la pestaña activa para que el
    // `canPop` del PopScope siempre refleje el índice actual.
    return ListenableBuilder(
      listenable: navigationShell,
      builder: (context, _) {
        // Si el usuario no está en la pestaña principal, el botón atrás
        // vuelve a Explorar en lugar de salir de la app.
        return PopScope(
          canPop: navigationShell.currentIndex == 0,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop && navigationShell.currentIndex != 0) {
              navigationShell.goBranch(0, initialLocation: false);
            }
          },
          child: Scaffold(
            body: navigationShell,
            bottomNavigationBar: NavigationBar(
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: (index) =>
                  navigationShell.goBranch(
                index,
                initialLocation: index == navigationShell.currentIndex,
              ),
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.explore_outlined),
                  selectedIcon: const Icon(Icons.explore_rounded),
                  label: l10n.exploreTab,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.bookmark_outline_rounded),
                  selectedIcon: const Icon(Icons.bookmark_rounded),
                  label: l10n.listsTab,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.person_outline_rounded),
                  selectedIcon: const Icon(Icons.person_rounded),
                  label: l10n.profile,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
