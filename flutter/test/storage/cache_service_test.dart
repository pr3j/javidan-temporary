import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:javidan/core/database/app_database.dart';
import 'package:javidan/core/storage/cache_service.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late AppDatabase db;
  late CacheService cache;
  setUp(() {
    db = AppDatabase(inMemoryForTests: true);
    cache = CacheService(db: db);
  });

  test('computeStats reports zero tracked media and a null db size in-memory', () async {
    final stats = await cache.computeStats();

    expect(stats.trackedMediaCount, 0);
    expect(stats.databaseBytes, isNull); // in-memory db has no file
  });

  test('computeStats reflects media rows that have been tracked', () async {
    await db.setCachedMediaPath('https://example.com/a.jpg', '/tmp/a.jpg');
    await db.setCachedMediaPath('https://example.com/b.jpg', '/tmp/b.jpg');

    final stats = await cache.computeStats();

    expect(stats.trackedMediaCount, 2);
  });

  test('clearTrackedMedia empties the tracked media table', () async {
    await db.setCachedMediaPath('https://example.com/a.jpg', '/tmp/nonexistent-a.jpg');
    await db.setCachedMediaPath('https://example.com/b.jpg', '/tmp/nonexistent-b.jpg');

    await cache.clearTrackedMedia();

    final stats = await cache.computeStats();
    expect(stats.trackedMediaCount, 0);
  });

  test('clearTrackedMedia does not throw when a tracked file no longer exists on disk', () async {
    await db.setCachedMediaPath('https://example.com/gone.jpg', '/tmp/does-not-exist-anywhere.jpg');

    // Should complete without throwing, per the best-effort delete contract.
    await expectLater(cache.clearTrackedMedia(), completes);
  });
}
