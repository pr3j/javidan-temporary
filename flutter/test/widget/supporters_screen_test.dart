import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:javidan/app/providers.dart';
import 'package:javidan/core/database/app_database.dart';
import 'package:javidan/core/localization/generated/app_localizations.dart';
import 'package:javidan/features/supporters/supporters_screen.dart';
import 'package:javidan/shared/repositories/supporter_repository.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  Future<void> pumpScreen(WidgetTester tester, AppDatabase db) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [supporterRepositoryProvider.overrideWithValue(SupporterRepository(db: db))],
        child: const MaterialApp(
          locale: Locale('en'),
          supportedLocales: [Locale('en'), Locale('fa'), Locale('de')],
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: SupportersScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows an honest empty state rather than a blank screen when there are no supporters yet', (tester) async {
    final db = AppDatabase(inMemoryForTests: true);

    await pumpScreen(tester, db);

    expect(find.text('No supporters yet'), findsOneWidget);
  });

  testWidgets('shows supporter names once they exist, most recent first', (tester) async {
    final db = AppDatabase(inMemoryForTests: true);
    await db.upsertSupporter({'id': 's1', 'name': 'Early Supporter', 'joinedAt': DateTime(2026, 1, 1).toIso8601String()});
    await db.upsertSupporter({'id': 's2', 'name': 'Later Supporter', 'joinedAt': DateTime(2026, 6, 1).toIso8601String()});

    await pumpScreen(tester, db);

    expect(find.text('Early Supporter'), findsOneWidget);
    expect(find.text('Later Supporter'), findsOneWidget);
    // "Later Supporter" joined more recently and should appear first.
    final earlyPos = tester.getTopLeft(find.text('Early Supporter')).dy;
    final laterPos = tester.getTopLeft(find.text('Later Supporter')).dy;
    expect(laterPos, lessThan(earlyPos));
  });

  testWidgets('never renders a currency symbol anywhere on screen', (tester) async {
    final db = AppDatabase(inMemoryForTests: true);
    await db.upsertSupporter({'id': 's1', 'name': 'A Generous Supporter', 'joinedAt': DateTime(2026, 1, 1).toIso8601String()});

    await pumpScreen(tester, db);

    for (final widget in tester.widgetList<Text>(find.byType(Text))) {
      final text = widget.data ?? '';
      expect(text, isNot(contains(r'$')));
      expect(text, isNot(matches(RegExp(r'[€£¥]'))));
    }
  });

  testWidgets('typing in the search field narrows the visible results', (tester) async {
    final db = AppDatabase(inMemoryForTests: true);
    await db.upsertSupporter({'id': 's1', 'name': 'Ferdowsi Fan', 'joinedAt': DateTime(2026, 1, 1).toIso8601String()});
    await db.upsertSupporter({'id': 's2', 'name': 'Anahita Admirer', 'joinedAt': DateTime(2026, 1, 2).toIso8601String()});

    await pumpScreen(tester, db);
    expect(find.text('Ferdowsi Fan'), findsOneWidget);
    expect(find.text('Anahita Admirer'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Ferdo');
    await tester.pump(const Duration(milliseconds: 350)); // past the search debounce
    await tester.pumpAndSettle();

    expect(find.text('Ferdowsi Fan'), findsOneWidget);
    expect(find.text('Anahita Admirer'), findsNothing);
  });
}
