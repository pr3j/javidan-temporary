import 'dart:io';

import 'package:flutter_cache_manager/flutter_cache_manager.dart';

import '../database/app_database.dart';

/// Cache management (§9, §40). Deliberately honest about what it can
/// measure: we report the size of things we control precisely (our own
/// SQLite database file, the count of media rows we're tracking) rather
/// than guessing at flutter_cache_manager's internal on-disk layout, which
/// is an implementation detail that can change between package versions.
class CacheStats {
  const CacheStats({required this.trackedMediaCount, required this.databaseBytes});

  final int trackedMediaCount;

  /// Size of javidan.db on disk, or null on an in-memory test database.
  final int? databaseBytes;
}

class CacheService {
  CacheService({AppDatabase? db}) : _db = db ?? AppDatabase.instance;

  final AppDatabase _db;

  Future<CacheStats> computeStats() async {
    final count = await _db.countCachedMedia();
    final dbBytes = await _db.databaseFileSizeBytes();
    return CacheStats(trackedMediaCount: count, databaseBytes: dbBytes);
  }

  /// Clears downloaded images (portraits, illustrations) via
  /// flutter_cache_manager. Does not touch app data — only re-fetchable
  /// media.
  Future<void> clearImageCache() async {
    await DefaultCacheManager().emptyCache();
  }

  /// Forgets our own record of downloaded media files and deletes the
  /// files themselves where they still exist. Missing files are ignored
  /// (§34 — the filesystem can disappear things out from under us too).
  Future<void> clearTrackedMedia() async {
    final paths = await _db.clearCachedMediaRecords();
    for (final path in paths) {
      try {
        final file = File(path);
        if (await file.exists()) await file.delete();
      } catch (_) {
        // Best-effort — a file we can't delete isn't worth crashing over.
      }
    }
  }

  Future<void> clearAll() async {
    await clearImageCache();
    await clearTrackedMedia();
  }
}
