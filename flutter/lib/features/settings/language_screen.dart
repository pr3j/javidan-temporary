import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/localization/generated/app_localizations.dart';

class LanguageScreen extends ConsumerWidget {
  const LanguageScreen({super.key});

  static const _options = [
    (Locale('fa'), 'فارسی'),
    (Locale('en'), 'English'),
    (Locale('de'), 'Deutsch'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final current = ref.watch(localeControllerProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsLanguage)),
      body: ListView(
        children: _options
            .map(
              (option) => RadioListTile<Locale>(
                title: Text(option.$2),
                value: option.$1,
                groupValue: current,
                onChanged: (locale) => ref.read(localeControllerProvider.notifier).setLocale(locale),
              ),
            )
            .toList(),
      ),
    );
  }
}
