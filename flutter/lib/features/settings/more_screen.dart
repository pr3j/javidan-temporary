import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/design_system/tokens/app_spacing.dart';
import '../../core/localization/generated/app_localizations.dart';

/// §18: the "بیشتر / More" destination — everything that isn't one of the
/// five primary tabs lives here: search, provenance browsing, creator,
/// donation, open source, and settings. Keeps the bottom nav to six items.
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final items = <(IconData, String, String)>[
      (Icons.search, l10n.searchHint, '/more/search'),
      (Icons.edit_note_outlined, l10n.contributeEntryPoint, '/more/contribute'),
      (Icons.favorite_border, l10n.settingsDonation, '/more/donation'),
      (Icons.groups_outlined, l10n.supportersTitle, '/more/supporters'),
      (Icons.person_outline, l10n.settingsCreator, '/more/creator'),
      (Icons.code_outlined, l10n.settingsOpenSource, '/more/opensource'),
      (Icons.settings_outlined, l10n.settingsTitle, '/more/settings'),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navMore)),
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        itemCount: items.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final (icon, label, route) = items[index];
          return ListTile(
            leading: Icon(icon),
            title: Text(label),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(route),
          );
        },
      ),
    );
  }
}
