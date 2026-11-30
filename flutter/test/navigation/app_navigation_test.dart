import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:javidan/app/app.dart';
import 'package:javidan/app/providers.dart';
import 'package:javidan/core/database/app_database.dart';
import 'package:javidan/core/networking/connectivity_checker.dart';
import 'package:javidan/core/storage/local_prefs.dart';
import 'package:javidan/features/sync/sync_service.dart';
import 'package:javidan/shared/repositories/calendar_repository.dart';
import 'package:javidan/shared/repositories/person_repository.dart';
import 'package:javidan/shared/repositories/shahnameh_repository.dart';
import 'package:javidan/shared/repositories/source_repository.dart';
import 'package:javidan/shared/repositories/supporter_repository.dart';

/// Never touches the network — offline is a legitimate, fully-supported
/// state the home screen already handles, and is the only sensible
/// choice for a test that must not depend on real connectivity.
class _AlwaysOffline implements ConnectivityChecker {
  const _AlwaysOffline();
  @override
  Future<bool> get isOffline async => true;
}

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    LocalPrefs.resetForTest();
  });

  List<Override> overridesFor(AppDatabase db) => [
        personRepositoryProvider.overrideWithValue(PersonRepository(db: db)),
        shahnamehRepositoryProvider.overrideWithValue(ShahnamehRepository(db: db)),
        calendarRepositoryProvider.overrideWithValue(CalendarRepository(db: db)),
        sourceRepositoryProvider.overrideWithValue(SourceRepository(db: db)),
        supporterRepositoryProvider.overrideWithValue(SupporterRepository(db: db)),
        syncServiceProvider.overrideWithValue(SyncService(db: db, connectivity: const _AlwaysOffline())),
      ];

  Future<void> bootToToday(WidgetTester tester, AppDatabase db) async {
    await tester.pumpWidget(ProviderScope(overrides: overridesFor(db), child: const JavidanApp()));
    // Clears the splash screen's ~1.1s entrance delay.
    await tester.pumpAndSettle(const Duration(seconds: 2));
  }

  testWidgets('tapping each bottom navigation destination switches to the correct screen', (tester) async {
    final db = AppDatabase(inMemoryForTests: true);
    await bootToToday(tester, db);

    // Splash has already navigated to /today by this point.
    expect(find.byIcon(Icons.wb_twilight), findsWidgets); // selected icon for Today

    await tester.tap(find.byIcon(Icons.auto_stories_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Shahnameh'), findsWidgets);

    await tester.tap(find.byIcon(Icons.calendar_month_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Calendar'), findsWidgets);

    await tester.tap(find.byIcon(Icons.local_florist_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Memory'), findsWidgets);

    await tester.tap(find.byIcon(Icons.public_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Iran'), findsWidgets);

    await tester.tap(find.byIcon(Icons.more_horiz));
    await tester.pumpAndSettle();
    expect(find.text('More'), findsWidgets);
  });

  testWidgets('a deep link into Contribute pre-fills category and topic from query parameters', (tester) async {
    final db = AppDatabase(inMemoryForTests: true);
    await bootToToday(tester, db);

    final context = tester.element(find.byType(Scaffold).first);
    GoRouter.of(context).go('/more/contribute?category=calendar&topic=Mehregan');
    await tester.pumpAndSettle();

    // The category dropdown shows the pre-filled selection's label.
    expect(find.text('Calendar or festival'), findsOneWidget);

    // The topic field's controller carries the pre-filled value — checked
    // via the controller directly, since TextField content is not a Text
    // widget in the tree.
    final topicField = tester.widget<TextField>(
      find.byWidgetPredicate((w) => w is TextField && w.decoration?.labelText == 'Topic'),
    );
    expect(topicField.controller?.text, 'Mehregan');
  });
}
