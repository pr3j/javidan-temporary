import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// §41: opt-in local reminders — today's remembrance, today's Shahnameh
/// reading, important cultural dates. Never mandatory, never spammy, no
/// engagement manipulation. Every schedule call here is a direct result
/// of a person turning a toggle on in Settings — nothing schedules itself
/// on its own initiative.
///
/// IMPORTANT — read before shipping:
/// This is real, working scheduling logic (`zonedSchedule` with
/// `matchDateTimeComponents: DateTimeComponents.time`, the current
/// non-deprecated API — the plugin removed `schedule()` /
/// `showDailyAtTime()` in v15), but it has NOT been exercised against a
/// real Android/iOS build, since `android/` and `ios/` don't exist in
/// this scaffold yet (run `flutter create .` first). In particular:
///   - Android 13+ needs a runtime notification permission. The request
///     method name on `AndroidFlutterLocalNotificationsPlugin` has moved
///     between plugin releases — confirm it against the version pinned
///     in pubspec.yaml and adjust `requestPermission()` if needed.
///   - `@mipmap/ic_launcher` below is a placeholder small icon. Android's
///     design guidance wants a dedicated small monochrome notification
///     icon, not the full launcher icon — add one under
///     `android/app/src/main/res/drawable/` and reference it here.
///   - `AndroidScheduleMode.inexactAllowWhileIdle` is deliberate, not an
///     oversight: it avoids requesting the sensitive "exact alarm"
///     permission for what are gentle daily reminders, not
///     time-critical alerts — in keeping with "no spam" in §41.
abstract class NotificationService {
  Future<bool> requestPermission();

  Future<void> scheduleDaily({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
  });

  Future<void> cancel(int id);
  Future<void> cancelAll();
}

/// Stable ids for the notification "slots" this app schedules, reused so
/// re-scheduling replaces rather than duplicates a reminder.
class NotificationIds {
  NotificationIds._();
  static const dailyPerson = 1;
  static const dailyShahnameh = 2;
}

class LocalNotificationService implements NotificationService {
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> _ensureInitialized() async {
    if (_initialized) return;

    tz_data.initializeTimeZones();
    try {
      final name = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(name));
    } catch (_) {
      // Fall back to whatever the timezone package defaults to rather
      // than crash — a reminder an hour off beats the app failing to
      // start (§34: assume things fail, degrade gracefully).
    }

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();
    await _plugin.initialize(const InitializationSettings(android: androidInit, iOS: iosInit));
    _initialized = true;
  }

  @override
  Future<bool> requestPermission() async {
    await _ensureInitialized();

    final iosGranted = await _plugin
        .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);

    final androidGranted = await _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    return (iosGranted ?? true) && (androidGranted ?? true);
  }

  @override
  Future<void> scheduleDaily({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
  }) async {
    await _ensureInitialized();

    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    await _plugin.zonedSchedule(
      id,
      title,
      body,
      scheduled,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'javidan_daily',
          'Daily reminders',
          channelDescription: "Today's remembrance and Shahnameh reading",
          importance: Importance.low,
          priority: Priority.low,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  @override
  Future<void> cancel(int id) async {
    await _ensureInitialized();
    await _plugin.cancel(id);
  }

  @override
  Future<void> cancelAll() async {
    await _ensureInitialized();
    await _plugin.cancelAll();
  }
}
