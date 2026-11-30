import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:javidan/app/providers.dart';
import 'package:javidan/core/database/app_database.dart';
import 'package:javidan/core/localization/generated/app_localizations.dart';
import 'package:javidan/features/memory/person_list_screen.dart';
import 'package:javidan/shared/repositories/person_repository.dart';

/// Covers the wide-screen master-detail split introduced in
/// PersonListScreen — specifically the part with no other test coverage:
/// selecting a person shows their detail inline, without navigating away
/// from the list (no route push happens in this mode), and switching the
/// selection correctly replaces the shown detail rather than stacking or
/// going stale. This does NOT need a real GoRouter: the widget only calls
/// `context.push` from the narrow-mode code path, which a wide MediaQuery
/// never reaches.
void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  Future<void> pumpWide(WidgetTester tester, AppDatabase db) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [personRepositoryProvider.overrideWithValue(PersonRepository(db: db))],
        child: MediaQuery(
          data: const MediaQueryData(size: Size(1000, 800)), // above AppBreakpoints.wide (600)
          child: const MaterialApp(
            locale: Locale('en'),
            supportedLocales: [Locale('en'), Locale('fa'), Locale('de')],
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: PersonListScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('on a wide screen, nothing selected shows the empty-state prompt, not a blank pane', (tester) async {
    final db = AppDatabase(inMemoryForTests: true);
    await db.upsertPerson({'id': 'p1', 'name': 'Rudaki', 'evidenceStatus': 'traditional'});

    await pumpWide(tester, db);

    expect(find.text('Nothing selected'), findsOneWidget);
  });

  testWidgets('selecting a person shows their detail inline, in the same screen', (tester) async {
    final db = AppDatabase(inMemoryForTests: true);
    await db.upsertPerson({'id': 'p1', 'name': 'Rudaki', 'evidenceStatus': 'traditional'});

    await pumpWide(tester, db);
    expect(find.text('Nothing selected'), findsOneWidget);

    await tester.tap(find.text('Rudaki'));
    await tester.pumpAndSettle();

    // The name now appears twice: once in the list row, once in the
    // inline detail pane — proving the detail actually rendered rather
    // than just updating a selection highlight.
    expect(find.text('Rudaki'), findsNWidgets(2));
    expect(find.text('Nothing selected'), findsNothing);
  });

  testWidgets('switching selection replaces the detail pane rather than stacking or going stale', (tester) async {
    final db = AppDatabase(inMemoryForTests: true);
    await db.upsertPerson({'id': 'p1', 'name': 'Rudaki', 'evidenceStatus': 'traditional'});
    await db.upsertPerson({'id': 'p2', 'name': 'Ferdowsi', 'evidenceStatus': 'attested'});

    await pumpWide(tester, db);

    await tester.tap(find.text('Ferdowsi').first);
    await tester.pumpAndSettle();
    expect(find.text('Ferdowsi'), findsNWidgets(2));

    await tester.tap(find.text('Rudaki').first);
    await tester.pumpAndSettle();

    // Now showing Rudaki's detail; Ferdowsi should be back to appearing
    // only once (the list row) rather than twice (list row + stale detail).
    expect(find.text('Rudaki'), findsNWidgets(2));
    expect(find.text('Ferdowsi'), findsOneWidget);
  });

  testWidgets('the embedded detail screen does not show a back button that could pop the whole tab', (tester) async {
    final db = AppDatabase(inMemoryForTests: true);
    await db.upsertPerson({'id': 'p1', 'name': 'Rudaki', 'evidenceStatus': 'traditional'});

    await pumpWide(tester, db);
    await tester.tap(find.text('Rudaki'));
    await tester.pumpAndSettle();

    // No BackButton anywhere — confirms the hand-traced ModalRoute/canPop
    // analysis in the PersonListScreen doc comment holds in practice:
    // embedding PersonDetailScreen inline does not introduce a stray
    // back affordance that could pop the Memory tab itself.
    expect(find.byType(BackButton), findsNothing);
  });
}
