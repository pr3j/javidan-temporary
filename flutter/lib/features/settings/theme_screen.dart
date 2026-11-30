import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/localization/generated/app_localizations.dart';
import '../../core/storage/local_prefs.dart';

class ThemeScreen extends ConsumerWidget {
  const ThemeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final current = ref.watch(themeModeControllerProvider);

    Widget option(AppThemeMode mode, String label) => RadioListTile<AppThemeMode>(
          title: Text(label),
          value: mode,
          groupValue: current,
          onChanged: (m) => ref.read(themeModeControllerProvider.notifier).setMode(m!),
        );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTheme)),
      body: ListView(
        children: [
          option(AppThemeMode.system, 'System'),
          option(AppThemeMode.light, 'Light'),
          option(AppThemeMode.dark, 'Dark'),
        ],
      ),
    );
  }
}
