import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppThemeMode { light, dark, system }

/// Small, local-only user settings (§40). Deliberately NOT synced anywhere,
/// NOT tied to an account (§30, §31) — this is the whole point of Javidan
/// requiring no login.
class LocalPrefs {
  LocalPrefs._(this._prefs);

  final SharedPreferences _prefs;

  static LocalPrefs? _instance;

  static Future<LocalPrefs> instance() async {
    if (_instance != null) return _instance!;
    final prefs = await SharedPreferences.getInstance();
    _instance = LocalPrefs._(prefs);
    return _instance!;
  }

  /// Clears the cached singleton so the next `instance()` call creates a
  /// fresh one. LocalPrefs is a genuine process-wide singleton in the app
  /// (that's the point — one source of truth for settings) but tests need
  /// a clean slate between cases; this is that seam, and nothing else.
  @visibleForTesting
  static void resetForTest() {
    _instance = null;
  }

  static const _kLocale = 'locale_code';
  static const _kThemeMode = 'theme_mode';
  static const _kTextScale = 'text_scale';
  static const _kReducedMotion = 'reduced_motion';
  static const _kDefaultCalendarSystem = 'default_calendar_system';
  static const _kDownloadOverWifiOnly = 'download_wifi_only';
  static const _kHasCompletedOnboarding = 'has_completed_onboarding';
  static const _kDailyPersonNotif = 'notif_daily_person';
  static const _kDailyShahnamehNotif = 'notif_daily_shahnameh';
  static const _kLastContributionAt = 'last_contribution_submitted_at';

  String? get localeCode => _prefs.getString(_kLocale);
  Future<void> setLocaleCode(String? code) async =>
      code == null ? _prefs.remove(_kLocale) : _prefs.setString(_kLocale, code);

  AppThemeMode get themeMode {
    final raw = _prefs.getString(_kThemeMode);
    return AppThemeMode.values.firstWhere((m) => m.name == raw, orElse: () => AppThemeMode.system);
  }

  Future<void> setThemeMode(AppThemeMode mode) => _prefs.setString(_kThemeMode, mode.name);

  double get textScale => _prefs.getDouble(_kTextScale) ?? 1.0;
  Future<void> setTextScale(double scale) => _prefs.setDouble(_kTextScale, scale);

  bool get reducedMotion => _prefs.getBool(_kReducedMotion) ?? false;
  Future<void> setReducedMotion(bool value) => _prefs.setBool(_kReducedMotion, value);

  String? get defaultCalendarSystemId => _prefs.getString(_kDefaultCalendarSystem);
  Future<void> setDefaultCalendarSystemId(String id) => _prefs.setString(_kDefaultCalendarSystem, id);

  bool get downloadOverWifiOnly => _prefs.getBool(_kDownloadOverWifiOnly) ?? true;
  Future<void> setDownloadOverWifiOnly(bool value) => _prefs.setBool(_kDownloadOverWifiOnly, value);

  bool get hasCompletedOnboarding => _prefs.getBool(_kHasCompletedOnboarding) ?? false;
  Future<void> setHasCompletedOnboarding(bool value) => _prefs.setBool(_kHasCompletedOnboarding, value);

  // --- Notifications (§41) — opt-in, off by default -----------------------

  bool get dailyPersonNotificationsEnabled => _prefs.getBool(_kDailyPersonNotif) ?? false;
  Future<void> setDailyPersonNotificationsEnabled(bool value) => _prefs.setBool(_kDailyPersonNotif, value);

  bool get dailyShahnamehNotificationsEnabled => _prefs.getBool(_kDailyShahnamehNotif) ?? false;
  Future<void> setDailyShahnamehNotificationsEnabled(bool value) => _prefs.setBool(_kDailyShahnamehNotif, value);

  // --- Community contribution (§29) ----------------------------------------

  DateTime? get lastContributionSubmittedAt {
    final raw = _prefs.getString(_kLastContributionAt);
    return raw == null ? null : DateTime.tryParse(raw);
  }

  Future<void> setLastContributionSubmittedAt(DateTime time) =>
      _prefs.setString(_kLastContributionAt, time.toIso8601String());
}
