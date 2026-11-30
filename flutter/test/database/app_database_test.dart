import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:javidan/core/database/app_database.dart';

void main() {
  setUpAll(() {
    // sqflite_common_ffi lets AppDatabase's real sqflite calls run under
    // plain `flutter test` — no device, no path_provider platform channel.
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late AppDatabase db;
  setUp(() {
    db = AppDatabase(inMemoryForTests: true);
  });

  group('People', () {
    test('upsert then get round-trips the full record, including fields beyond the indexed columns', () async {
      await db.upsertPerson({
        'id': 'p1',
        'name': 'Test Person',
        'dayOfYear': 5,
        'evidenceStatus': 'attested',
        'shortDescription': {'en': 'A description'},
      });

      final row = await db.getPerson('p1');

      expect(row, isNotNull);
      expect(row!['name'], 'Test Person');
      expect(row['shortDescription'], {'en': 'A description'});
    });

    test('getPerson returns null for an id that was never stored', () async {
      expect(await db.getPerson('does-not-exist'), isNull);
    });

    test('getPersonForDayOfYear finds the matching record and no other', () async {
      await db.upsertPerson({'id': 'p1', 'name': 'A', 'dayOfYear': 10});
      await db.upsertPerson({'id': 'p2', 'name': 'B', 'dayOfYear': 20});

      final row = await db.getPersonForDayOfYear(20);

      expect(row?['id'], 'p2');
    });

    test('searchPeople matches a partial, case-insensitive name', () async {
      await db.upsertPerson({'id': 'p1', 'name': 'Rudaki'});
      await db.upsertPerson({'id': 'p2', 'name': 'Ferdowsi'});

      final results = await db.searchPeople('rud');

      expect(results, hasLength(1));
      expect(results.first['id'], 'p1');
    });

    test('upsert replaces an existing record with the same id rather than duplicating it', () async {
      await db.upsertPerson({'id': 'p1', 'name': 'Old Name'});
      await db.upsertPerson({'id': 'p1', 'name': 'New Name'});

      final rows = await db.listPeople();

      expect(rows, hasLength(1));
      expect(rows.first['name'], 'New Name');
    });
  });

  group('Shahnameh sections', () {
    test('listShahnamehSections returns records ordered by sort_order', () async {
      await db.upsertShahnamehSection({'id': 's2', 'title': 'Second', 'order': 2});
      await db.upsertShahnamehSection({'id': 's1', 'title': 'First', 'order': 1});

      final rows = await db.listShahnamehSections();

      expect(rows.map((r) => r['id']), ['s1', 's2']);
    });
  });

  group('Reading progress', () {
    test('a section starts out not completed', () async {
      expect(await db.getCompletedSectionIds(), isEmpty);
    });

    test('marking complete then incomplete round-trips correctly', () async {
      await db.setReadingProgress('s1', completed: true);
      expect(await db.getCompletedSectionIds(), contains('s1'));

      await db.setReadingProgress('s1', completed: false);
      expect(await db.getCompletedSectionIds(), isNot(contains('s1')));
    });
  });

  group('Dataset versions (sync bookkeeping)', () {
    test('an unseen dataset defaults to version 0', () async {
      expect(await db.getDatasetVersion('people'), 0);
    });

    test('setDatasetVersion persists and getDatasetVersion reads it back', () async {
      await db.setDatasetVersion('people', 8);
      expect(await db.getDatasetVersion('people'), 8);

      await db.setDatasetVersion('people', 9);
      expect(await db.getDatasetVersion('people'), 9);
    });
  });

  group('Cached media', () {
    test('an unseen url has no cached path', () async {
      expect(await db.getCachedMediaPath('https://example.com/x.jpg'), isNull);
    });

    test('setCachedMediaPath persists and getCachedMediaPath reads it back', () async {
      await db.setCachedMediaPath('https://example.com/x.jpg', '/local/x.jpg', sizeBytes: 1024);
      expect(await db.getCachedMediaPath('https://example.com/x.jpg'), '/local/x.jpg');
    });
  });
}
