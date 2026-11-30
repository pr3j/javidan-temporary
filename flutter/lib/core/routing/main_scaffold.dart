import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../localization/generated/app_localizations.dart';

/// The shell around Javidan's six primary destinations (§18). Deliberately
/// small and quiet — a NavigationBar, nothing else competing for attention.
class MainScaffold extends StatelessWidget {
  const MainScaffold({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.wb_twilight_outlined), selectedIcon: const Icon(Icons.wb_twilight), label: l10n.navToday),
          NavigationDestination(icon: const Icon(Icons.auto_stories_outlined), selectedIcon: const Icon(Icons.auto_stories), label: l10n.navShahnameh),
          NavigationDestination(icon: const Icon(Icons.calendar_month_outlined), selectedIcon: const Icon(Icons.calendar_month), label: l10n.navCalendar),
          NavigationDestination(icon: const Icon(Icons.local_florist_outlined), selectedIcon: const Icon(Icons.local_florist), label: l10n.navMemory),
          NavigationDestination(icon: const Icon(Icons.public_outlined), selectedIcon: const Icon(Icons.public), label: l10n.navArchive),
          NavigationDestination(icon: const Icon(Icons.more_horiz), selectedIcon: const Icon(Icons.more_horiz), label: l10n.navMore),
        ],
      ),
    );
  }
}
