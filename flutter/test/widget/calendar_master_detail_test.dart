import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:javidan/app/providers.dart';
import 'package:javidan/core/database/app_database.dart';
import 'package:javidan/core/localization/generated/app_localizations.dart';
import 'package:javidan/features/calendar/calendar_screen.dart';
import 'package:javidan/shared/repositories/calendar_repository.dart';

/// The Calendar equivalent of test/widget/person_master_detail_test.dart —
/// same pattern, same risk (the wide-screen split had zero coverage),
/// same reasoning for why no GoRouter is needed here: `context.push` in
/// CalendarScreen only fires from the narrow-mode code path.
void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  Future<void> pumpWide(WidgetTester tester, AppDatabase db) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [calendarRepositoryProvider.overrideWithValue(CalendarRepository(db: db))],
        child: MediaQuery(
          data: const MediaQueryData(size: Size(1000, 800)),
          child: const MaterialApp(
            locale: Locale('en'),
            supportedLocales: [Locale('en'), Locale('fa'), Locale('de')],
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: CalendarScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> seedOneSystemTwoEvents(AppDatabase db) async {
    await db.upsertCalendarSystem({'id': 'sys1', 'name': 'Test Calendar', 'isDefault': true});
    await db.upsertCalendarEvent({'id': 'e1', 'name': 'Mehregan', 'calendarSystemId': 'sys1', 'evidenceStatus': 'traditional'});
    await db.upsertCalendarEvent({'id': 'e2', 'name': 'Nowruz', 'calendarSystemId': 'sys1', 'evidenceStatus': 'attested'});
  }

  testWidgets('on a wide screen, nothing selected shows the empty-state prompt', (tester) async {
    final db = AppDatabase(inMemoryForTests: true);
    await seedOneSystemTwoEvents(db);

    await pumpWide(tester, db);

    expect(find.text('Nothing selected'), findsOneWidget);
  });

  testWidgets('selecting an event shows its detail inline, in the same screen', (tester) async {
    final db = AppDatabase(inMemoryForTests: true);
    await seedOneSystemTwoEvents(db);

    await pumpWide(tester, db);
    await tester.tap(find.text('Mehregan').first);
    await tester.pumpAndSettle();

    // Appears twice: the list row plus the inline detail pane's heading.
    expect(find.text('Mehregan'), findsNWidgets(2));
    expect(find.text('Nothing selected'), findsNothing);
  });

  testWidgets('switching selection replaces the detail pane rather than going stale', (tester) async {
    final db = AppDatabase(inMemoryForTests: true);
    await seedOneSystemTwoEvents(db);

    await pumpWide(tester, db);

    await tester.tap(find.text('Mehregan').first);
    await tester.pumpAndSettle();
    expect(find.text('Mehregan'), findsNWidgets(2));

    await tester.tap(find.text('Nowruz').first);
    await tester.pumpAndSettle();

    expect(find.text('Nowruz'), findsNWidgets(2));
    expect(find.text('Mehregan'), findsOneWidget); // back to just the list row
  });

  testWidgets('the embedded event detail does not show a back button that could pop the whole tab', (tester) async {
    final db = AppDatabase(inMemoryForTests: true);
    await seedOneSystemTwoEvents(db);

    await pumpWide(tester, db);
    await tester.tap(find.text('Mehregan').first);
    await tester.pumpAndSettle();

    expect(find.byType(BackButton), findsNothing);
  });
}
