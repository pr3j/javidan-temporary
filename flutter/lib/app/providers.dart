import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/storage/cache_service.dart';
import '../core/storage/local_prefs.dart';
import '../features/notifications/notification_service.dart';
import '../features/sync/sync_service.dart';
import '../shared/models/calendar_event.dart';
import '../shared/models/calendar_system.dart';
import '../shared/models/person.dart';
import '../shared/models/shahnameh_section.dart';
import '../shared/repositories/calendar_repository.dart';
import '../shared/repositories/person_repository.dart';
import '../shared/repositories/shahnameh_repository.dart';
import '../shared/repositories/source_repository.dart';
import '../shared/repositories/supporter_repository.dart';

// --- Repositories (singletons for the app's lifetime) ----------------------

final personRepositoryProvider = Provider<PersonRepository>((ref) => PersonRepository());
final shahnamehRepositoryProvider = Provider<ShahnamehRepository>((ref) => ShahnamehRepository());
final calendarRepositoryProvider = Provider<CalendarRepository>((ref) => CalendarRepository());
final sourceRepositoryProvider = Provider<SourceRepository>((ref) => SourceRepository());
final supporterRepositoryProvider = Provider<SupporterRepository>((ref) => SupporterRepository());
final syncServiceProvider = Provider<SyncService>((ref) => SyncService());
final cacheServiceProvider = Provider<CacheService>((ref) => CacheService());
final notificationServiceProvider = Provider<NotificationService>((ref) => LocalNotificationService());

// --- Local preferences / app settings --------------------------------------

final localPrefsProvider = FutureProvider<LocalPrefs>((ref) => LocalPrefs.instance());

class LocaleController extends StateNotifier<Locale?> {
  LocaleController(this._ref) : super(null) {
    _load();
  }
  final Ref _ref;

  Future<void> _load() async {
    final prefs = await _ref.read(localPrefsProvider.future);
    final code = prefs.localeCode;
    if (code != null) state = Locale(code);
  }

  Future<void> setLocale(Locale? locale) async {
    state = locale;
    final prefs = await _ref.read(localPrefsProvider.future);
    await prefs.setLocaleCode(locale?.languageCode);
  }
}

final localeControllerProvider = StateNotifierProvider<LocaleController, Locale?>((ref) => LocaleController(ref));

class ThemeModeController extends StateNotifier<AppThemeMode> {
  ThemeModeController(this._ref) : super(AppThemeMode.system) {
    _load();
  }
  final Ref _ref;

  Future<void> _load() async {
    final prefs = await _ref.read(localPrefsProvider.future);
    state = prefs.themeMode;
  }

  Future<void> setMode(AppThemeMode mode) async {
    state = mode;
    final prefs = await _ref.read(localPrefsProvider.future);
    await prefs.setThemeMode(mode);
  }
}

final themeModeControllerProvider = StateNotifierProvider<ThemeModeController, AppThemeMode>((ref) => ThemeModeController(ref));

class ReducedMotionController extends StateNotifier<bool> {
  ReducedMotionController(this._ref) : super(false) {
    _load();
  }
  final Ref _ref;

  Future<void> _load() async {
    final prefs = await _ref.read(localPrefsProvider.future);
    state = prefs.reducedMotion;
  }

  Future<void> setReducedMotion(bool value) async {
    state = value;
    final prefs = await _ref.read(localPrefsProvider.future);
    await prefs.setReducedMotion(value);
  }
}

final reducedMotionControllerProvider = StateNotifierProvider<ReducedMotionController, bool>((ref) => ReducedMotionController(ref));

// --- Content providers -------------------------------------------------

final todayPersonProvider = FutureProvider<Person?>((ref) => ref.watch(personRepositoryProvider).getToday());

final personByIdProvider = FutureProvider.family<Person?, String>(
  (ref, id) => ref.watch(personRepositoryProvider).getById(id),
);

final peopleListProvider = FutureProvider<List<Person>>((ref) => ref.watch(personRepositoryProvider).list());

final personSearchProvider = FutureProvider.family<List<Person>, String>(
  (ref, query) => ref.watch(personRepositoryProvider).search(query),
);

final nextShahnamehSectionProvider = FutureProvider<ShahnamehSection?>(
  (ref) => ref.watch(shahnamehRepositoryProvider).nextUpSection(),
);

final shahnamehSectionsProvider = FutureProvider<List<ShahnamehSection>>(
  (ref) => ref.watch(shahnamehRepositoryProvider).listSections(),
);

final shahnamehSectionByIdProvider = FutureProvider.family<ShahnamehSection?, String>(
  (ref, id) => ref.watch(shahnamehRepositoryProvider).getSection(id),
);

final completedSectionIdsProvider = FutureProvider<Set<String>>(
  (ref) => ref.watch(shahnamehRepositoryProvider).completedSectionIds(),
);

final calendarSystemsProvider = FutureProvider<List<CalendarSystem>>(
  (ref) => ref.watch(calendarRepositoryProvider).listSystems(),
);

final calendarEventsProvider = FutureProvider.family<List<CalendarEvent>, String?>(
  (ref, systemId) => ref.watch(calendarRepositoryProvider).listEvents(calendarSystemId: systemId),
);

final calendarEventByIdProvider = FutureProvider.family<CalendarEvent?, String>(
  (ref, id) => ref.watch(calendarRepositoryProvider).getEvent(id),
);

/// True once a sync attempt has completed (successfully or not) since app
/// launch. Screens can watch this to decide whether to show a subtle
/// "checking for updates" affordance.
final syncResultProvider = FutureProvider<SyncResult>((ref) => ref.watch(syncServiceProvider).sync());

final cacheStatsProvider = FutureProvider<CacheStats>((ref) => ref.watch(cacheServiceProvider).computeStats());
