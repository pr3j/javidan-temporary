import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:javidan/core/database/app_database.dart';

/// A true migration test — verifying `onUpgrade` correctly transforms a
/// version-1 database into version 2 — cannot exist yet, because there is
/// no version 2. Manufacturing a schema change purely to have something
/// to migrate would add unjustified churn rather than serve the app.
///
/// What CAN be verified now, and is the direct groundwork for a real
/// migration test the day a version 2 exists: that `onCreate` produces
/// exactly the complete table and index set the rest of the codebase
/// depends on. If a future migration ever needs to assert "version 1
/// looked like X before upgrading", this is where that assertion for X
/// belongs.
void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  const expectedTables = {
    'people',
    'shahnameh_sections',
    'calendar_systems',
    'calendar_events',
    'sources',
    'content_versions',
    'cached_media',
    'reading_progress',
    'supporters',
  };

  test('onCreate produces every table the repositories depend on, and no others', () async {
    final db = AppDatabase(inMemoryForTests: true);
    final database = await db.database;

    final rows = await database.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%' AND name != 'android_metadata'",
    );
    final actualTables = rows.map((r) => r['name'] as String).toSet();

    expect(actualTables, expectedTables);
  });

  test('the people table has the day-of-year index the home screen\'s daily lookup depends on', () async {
    final db = AppDatabase(inMemoryForTests: true);
    final database = await db.database;

    final rows = await database.rawQuery("SELECT name FROM sqlite_master WHERE type = 'index' AND tbl_name = 'people'");
    final indexNames = rows.map((r) => r['name'] as String).toSet();

    expect(indexNames, contains('idx_people_day'));
  });

  test('the supporters table has the joined_at index the recency ordering depends on', () async {
    final db = AppDatabase(inMemoryForTests: true);
    final database = await db.database;

    final rows = await database.rawQuery("SELECT name FROM sqlite_master WHERE type = 'index' AND tbl_name = 'supporters'");
    final indexNames = rows.map((r) => r['name'] as String).toSet();

    expect(indexNames, contains('idx_supporters_joined'));
  });
}
