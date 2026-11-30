import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:javidan/core/database/app_database.dart';
import 'package:javidan/shared/repositories/supporter_repository.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late AppDatabase db;
  late SupporterRepository repo;
  setUp(() {
    db = AppDatabase(inMemoryForTests: true);
    repo = SupporterRepository(db: db);
  });

  Future<void> seed(int count) async {
    final records = List.generate(
      count,
      (i) => {
        'id': 's$i',
        'name': 'Supporter $i',
        'joinedAt': DateTime(2026, 1, 1).add(Duration(days: i)).toIso8601String(),
      },
    );
    await repo.upsertAll(records);
  }

  test('an empty archive returns an empty first page rather than an error', () async {
    final page = await repo.page(offset: 0, limit: 30);
    expect(page, isEmpty);
    expect(await repo.count(), 0);
  });

  test('page returns entries most-recent-first', () async {
    await seed(3); // s0 joined first, s2 joined last

    final page = await repo.page(offset: 0, limit: 30);

    expect(page.map((s) => s.id), ['s2', 's1', 's0']);
  });

  test('page respects limit and offset for later pages', () async {
    await seed(75);

    final firstPage = await repo.page(offset: 0, limit: 30);
    final secondPage = await repo.page(offset: 30, limit: 30);
    final thirdPage = await repo.page(offset: 60, limit: 30);

    expect(firstPage, hasLength(30));
    expect(secondPage, hasLength(30));
    expect(thirdPage, hasLength(15)); // 75 total, last page is a partial page

    // No overlap between pages.
    final allIds = [...firstPage, ...secondPage, ...thirdPage].map((s) => s.id).toSet();
    expect(allIds, hasLength(75));
  });

  test('a page beyond the end of the list returns empty rather than erroring', () async {
    await seed(5);

    final page = await repo.page(offset: 100, limit: 30);

    expect(page, isEmpty);
  });

  test('search filters by a case-insensitive partial name match', () async {
    await repo.upsertAll([
      {'id': 'a', 'name': 'Ferdowsi', 'joinedAt': DateTime(2026, 1, 1).toIso8601String()},
      {'id': 'b', 'name': 'Anahita', 'joinedAt': DateTime(2026, 1, 2).toIso8601String()},
    ]);

    final results = await repo.page(offset: 0, limit: 30, query: 'ferdo');

    expect(results.map((s) => s.id), ['a']);
  });

  test('an empty search string behaves the same as no search at all', () async {
    await seed(3);

    final withEmptyQuery = await repo.page(offset: 0, limit: 30, query: '');
    final withNullQuery = await repo.page(offset: 0, limit: 30, query: null);

    expect(withEmptyQuery.map((s) => s.id), withNullQuery.map((s) => s.id));
  });

  test('upsert replaces an existing supporter rather than duplicating them', () async {
    await repo.upsertAll([
      {'id': 's1', 'name': 'Old Name', 'joinedAt': DateTime(2026, 1, 1).toIso8601String()},
    ]);
    await repo.upsertAll([
      {'id': 's1', 'name': 'Updated Name', 'joinedAt': DateTime(2026, 1, 1).toIso8601String()},
    ]);

    expect(await repo.count(), 1);
    final page = await repo.page(offset: 0, limit: 30);
    expect(page.single.name, 'Updated Name');
  });
}
