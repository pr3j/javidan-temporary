import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:javidan/core/database/app_database.dart';
import 'package:javidan/core/utils/date_utils.dart';
import 'package:javidan/shared/repositories/person_repository.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late AppDatabase db;
  late PersonRepository repo;
  setUp(() {
    db = AppDatabase(inMemoryForTests: true);
    repo = PersonRepository(db: db);
  });

  test('getToday returns null rather than fabricating a person when nothing matches', () async {
    await db.upsertPerson({'id': 'p1', 'name': 'Someone', 'dayOfYear': 999999}); // never today

    expect(await repo.getToday(), isNull);
  });

  test('getToday returns the record whose dayOfYear matches today', () async {
    final today = JavidanDateUtils.gregorianDayOfYear();
    await db.upsertPerson({'id': 'p1', 'name': 'Today Person', 'dayOfYear': today});
    await db.upsertPerson({'id': 'p2', 'name': 'Someone Else', 'dayOfYear': today == 1 ? 2 : 1});

    final person = await repo.getToday();

    expect(person?.id, 'p1');
  });

  test('search matches a partial name and returns a typed Person', () async {
    await db.upsertPerson({'id': 'p1', 'name': 'Ferdowsi', 'evidenceStatus': 'attested'});

    final results = await repo.search('ferdo');

    expect(results, hasLength(1));
    expect(results.first.name.pick('en'), 'Ferdowsi');
  });

  test('search returns nothing for a blank query rather than the whole archive', () async {
    await db.upsertPerson({'id': 'p1', 'name': 'Ferdowsi'});

    expect(await repo.search('   '), isEmpty);
  });

  test('list returns records sorted by name', () async {
    await db.upsertPerson({'id': 'p1', 'name': 'Zal'});
    await db.upsertPerson({'id': 'p2', 'name': 'Anahita'});

    final results = await repo.list();

    expect(results.map((p) => p.id), ['p2', 'p1']);
  });
}
