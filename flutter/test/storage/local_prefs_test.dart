import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:javidan/core/storage/local_prefs.dart';

void main() {
  setUp(() {
    // Reset both the mock platform data AND the LocalPrefs singleton so
    // each test gets a genuinely clean instance — resetting only one of
    // the two leaves the other holding stale state.
    SharedPreferences.setMockInitialValues({});
    LocalPrefs.resetForTest();
  });

  test('notification toggles default to off — nothing is scheduled until the person opts in', () async {
    final prefs = await LocalPrefs.instance();

    expect(prefs.dailyPersonNotificationsEnabled, isFalse);
    expect(prefs.dailyShahnamehNotificationsEnabled, isFalse);
  });

  test('setting a notification toggle persists and reads back correctly, without affecting the other', () async {
    final prefs = await LocalPrefs.instance();

    await prefs.setDailyPersonNotificationsEnabled(true);

    expect(prefs.dailyPersonNotificationsEnabled, isTrue);
    expect(prefs.dailyShahnamehNotificationsEnabled, isFalse);
  });

  test('reduced motion and download-over-wifi default sensibly', () async {
    final prefs = await LocalPrefs.instance();

    expect(prefs.reducedMotion, isFalse);
    expect(prefs.downloadOverWifiOnly, isTrue); // conservative default — don't burn mobile data
  });

  test('theme mode defaults to system and round-trips through each option', () async {
    final prefs = await LocalPrefs.instance();
    expect(prefs.themeMode, AppThemeMode.system);

    await prefs.setThemeMode(AppThemeMode.dark);
    expect(prefs.themeMode, AppThemeMode.dark);

    await prefs.setThemeMode(AppThemeMode.light);
    expect(prefs.themeMode, AppThemeMode.light);
  });

  test('locale code is unset by default and round-trips when set', () async {
    final prefs = await LocalPrefs.instance();
    expect(prefs.localeCode, isNull);

    await prefs.setLocaleCode('fa');
    expect(prefs.localeCode, 'fa');
  });
}
