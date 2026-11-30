import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/design_system/tokens/app_spacing.dart';
import '../../core/localization/generated/app_localizations.dart';
import '../notifications/notification_service.dart';

/// §41: opt-in reminders, off by default, no engagement pressure. Each
/// toggle here is the ONLY thing that ever schedules a notification —
/// nothing in the app schedules one on its own initiative.
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  Future<void> _setDailyPerson(bool enabled) async {
    final l10n = AppLocalizations.of(context)!;
    final prefs = await ref.read(localPrefsProvider.future);
    final notifications = ref.read(notificationServiceProvider);

    if (enabled) {
      final granted = await notifications.requestPermission();
      if (!granted) {
        _showMessage(l10n.notificationsPermissionDenied);
        return;
      }
      await notifications.scheduleDaily(
        id: NotificationIds.dailyPerson,
        title: l10n.homeTodaySectionTitle,
        body: l10n.homeRemembered,
        hour: 9,
        minute: 0,
      );
    } else {
      await notifications.cancel(NotificationIds.dailyPerson);
    }
    await prefs.setDailyPersonNotificationsEnabled(enabled);
    setState(() {});
  }

  Future<void> _setDailyShahnameh(bool enabled) async {
    final l10n = AppLocalizations.of(context)!;
    final prefs = await ref.read(localPrefsProvider.future);
    final notifications = ref.read(notificationServiceProvider);

    if (enabled) {
      final granted = await notifications.requestPermission();
      if (!granted) {
        _showMessage(l10n.notificationsPermissionDenied);
        return;
      }
      await notifications.scheduleDaily(
        id: NotificationIds.dailyShahnameh,
        title: l10n.shahnamehTodayReading,
        body: l10n.homeContinueShahnameh,
        hour: 9,
        minute: 0,
      );
    } else {
      await notifications.cancel(NotificationIds.dailyShahnameh);
    }
    await prefs.setDailyShahnamehNotificationsEnabled(enabled);
    setState(() {});
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final prefsAsync = ref.watch(localPrefsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.notificationsTitle)),
      body: prefsAsync.when(
        data: (prefs) => ListView(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.sm),
              child: Text(
                l10n.notificationsIntro,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.outline),
              ),
            ),
            SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              title: Text(l10n.notificationsDailyPerson),
              value: prefs.dailyPersonNotificationsEnabled,
              onChanged: _setDailyPerson,
            ),
            SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              title: Text(l10n.notificationsDailyShahnameh),
              value: prefs.dailyShahnamehNotificationsEnabled,
              onChanged: _setDailyShahnameh,
            ),
          ],
        ),
        loading: () => const SizedBox.shrink(),
        error: (e, s) => const SizedBox.shrink(),
      ),
    );
  }
}
