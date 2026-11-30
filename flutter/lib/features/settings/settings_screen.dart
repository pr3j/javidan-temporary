import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/config/env.dart';
import '../../core/design_system/tokens/app_spacing.dart';
import '../../core/design_system/widgets/responsive_constrained_width.dart';
import '../../core/localization/generated/app_localizations.dart';

/// §40: settings, deliberately not overloaded. Grouped so the page reads
/// as a short, calm list rather than a control panel.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final reducedMotion = ref.watch(reducedMotionControllerProvider);

    Widget sectionLabel(String text) => Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.xs),
          child: Text(text, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Theme.of(context).colorScheme.outline)),
        );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ResponsiveConstrainedWidth(
        child: ListView(
          children: [
            sectionLabel('—'),
            ListTile(leading: const Icon(Icons.language), title: Text(l10n.settingsLanguage), trailing: const Icon(Icons.chevron_right), onTap: () => context.push('/more/settings/language')),
            ListTile(leading: const Icon(Icons.palette_outlined), title: Text(l10n.settingsTheme), trailing: const Icon(Icons.chevron_right), onTap: () => context.push('/more/settings/theme')),
            SwitchListTile(
              secondary: const Icon(Icons.motion_photos_off_outlined),
              title: Text(l10n.settingsReducedMotion),
              value: reducedMotion,
              onChanged: (v) => ref.read(reducedMotionControllerProvider.notifier).setReducedMotion(v),
            ),
            const Divider(height: 1),
            ListTile(leading: const Icon(Icons.calendar_month_outlined), title: Text(l10n.settingsCalendarPreferences), trailing: const Icon(Icons.chevron_right), onTap: () {}),
            ListTile(leading: const Icon(Icons.download_outlined), title: Text(l10n.settingsOfflinePacks), trailing: const Icon(Icons.chevron_right), onTap: () => context.push('/more/settings/offline')),
            ListTile(leading: const Icon(Icons.notifications_outlined), title: Text(l10n.settingsNotifications), trailing: const Icon(Icons.chevron_right), onTap: () => context.push('/more/settings/notifications')),
            const Divider(height: 1),
            ListTile(leading: const Icon(Icons.privacy_tip_outlined), title: Text(l10n.settingsPrivacy), trailing: const Icon(Icons.chevron_right), onTap: () {}),
            ListTile(leading: const Icon(Icons.code_outlined), title: Text(l10n.settingsOpenSource), trailing: const Icon(Icons.chevron_right), onTap: () => context.push('/more/opensource')),
            ListTile(leading: const Icon(Icons.person_outline), title: Text(l10n.settingsCreator), trailing: const Icon(Icons.chevron_right), onTap: () => context.push('/more/creator')),
            ListTile(leading: const Icon(Icons.favorite_border), title: Text(l10n.settingsDonation), trailing: const Icon(Icons.chevron_right), onTap: () => context.push('/more/donation')),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: Text(l10n.settingsAbout),
              subtitle: Text('${l10n.appName} v${Env.appVersion}'),
            ),
          ],
        ),
      ),
    );
  }
}
