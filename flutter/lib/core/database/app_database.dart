import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

/// Javidan's local database (§32).
///
/// Design note: rather than a fully normalized relational schema (which
/// would need to anticipate every field the future research/content schema
/// might contain — explicitly against §46 "support schema evolution"), each
/// content entity is stored as an indexed row (id + the columns we actually
/// query on: name, date keys, dataset) plus a `data` JSON blob holding the
/// complete, source-of-truth record exactly as the remote archive delivers
/// it. This is a deliberate, pragmatic choice for a content-driven,
/// remotely-versioned archive — not a shortcut taken to avoid modelling.
///
/// `content_versions` and `cached_media` back the sync engine.
/// `reading_progress` backs the Shahnameh reader.
/// User preferences (locale, theme, text scale, reduced motion) live in
/// SharedPreferences via LocalPrefs — not here — since they are simple
/// key/value app settings rather than versioned archive content.
class AppDatabase {
  /// [inMemoryForTests] opens a `:memory:` SQLite database instead of a
  /// file under the app's documents directory — no `path_provider`
  /// platform channel required. Combine with `sqflite_common_ffi`'s
  /// `databaseFactory` in test `setUpAll()` to run this against plain
  /// `flutter test`, no device or emulator needed. Production code should
  /// always use the default `AppDatabase.instance` singleton.
  AppDatabase({this.inMemoryForTests = false});

  static final AppDatabase instance = AppDatabase();

  final bool inMemoryForTests;
  static const int _schemaVersion = 1;
  Database? _db;

  Future<Database> get database async => _db ??= await _open();

  Future<Database> _open() async {
    final path = inMemoryForTests
        ? ':memory:'
        : p.join((await getApplicationDocumentsDirectory()).path, 'javidan.db');
    return openDatabase(
      path,
      version: _schemaVersion,
      onCreate: (db, version) async {
        final batch = db.batch();

        batch.execute('''
          CREATE TABLE people (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            day_of_year INTEGER,
            evidence_status TEXT,
            data TEXT NOT NULL,
            updated_at TEXT NOT NULL
          )
        ''');
        batch.execute('CREATE INDEX idx_people_day ON people(day_of_year)');
        batch.execute('CREATE INDEX idx_people_name ON people(name)');

        batch.execute('''
          CREATE TABLE shahnameh_sections (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            sort_order INTEGER NOT NULL,
            data TEXT NOT NULL,
            updated_at TEXT NOT NULL
          )
        ''');
        batch.execute('CREATE INDEX idx_shahnameh_order ON shahnameh_sections(sort_order)');

        batch.execute('''
          CREATE TABLE calendar_systems (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            data TEXT NOT NULL,
            updated_at TEXT NOT NULL
          )
        ''');

        batch.execute('''
          CREATE TABLE calendar_events (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            calendar_system_id TEXT NOT NULL,
            evidence_status TEXT,
            data TEXT NOT NULL,
            updated_at TEXT NOT NULL
          )
        ''');
        batch.execute('CREATE INDEX idx_events_system ON calendar_events(calendar_system_id)');

        batch.execute('''
          CREATE TABLE sources (
            id TEXT PRIMARY KEY,
            data TEXT NOT NULL,
            updated_at TEXT NOT NULL
          )
        ''');

        batch.execute('''
          CREATE TABLE content_versions (
            dataset TEXT PRIMARY KEY,
            version INTEGER NOT NULL,
            updated_at TEXT NOT NULL
          )
        ''');

        batch.execute('''
          CREATE TABLE cached_media (
            url TEXT PRIMARY KEY,
            local_path TEXT NOT NULL,
            size_bytes INTEGER,
            downloaded_at TEXT NOT NULL
          )
        ''');

        batch.execute('''
          CREATE TABLE reading_progress (
            section_id TEXT PRIMARY KEY,
            completed INTEGER NOT NULL DEFAULT 0,
            updated_at TEXT NOT NULL
          )
        ''');

        batch.execute('''
          CREATE TABLE supporters (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            joined_at TEXT NOT NULL,
            data TEXT NOT NULL,
            updated_at TEXT NOT NULL
          )
        ''');
        batch.execute('CREATE INDEX idx_supporters_joined ON supporters(joined_at DESC)');
        batch.execute('CREATE INDEX idx_supporters_name ON supporters(name COLLATE NOCASE)');

        await batch.commit(noResult: true);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        // Additive migrations only — never destructive. Add `ALTER TABLE`
        // / new `CREATE TABLE` blocks here as the schema evolves, guarded
        // by `if (oldVersion < N)`. No migration exists yet because this
        // is schema version 1.
      },
    );
  }

  // --- People -------------------------------------------------------------

  Future<void> upsertPerson(Map<String, dynamic> record) async {
    final db = await database;
    await db.insert(
      'people',
      {
        'id': record['id'],
        'name': record['name'] ?? '',
        'day_of_year': record['dayOfYear'],
        'evidence_status': record['evidenceStatus'],
        'data': jsonEncode(record),
        'updated_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<String, dynamic>?> getPerson(String id) async {
    final db = await database;
    final rows = await db.query('people', where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return null;
    return jsonDecode(rows.first['data'] as String) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>?> getPersonForDayOfYear(int dayOfYear) async {
    final db = await database;
    final rows = await db.query('people', where: 'day_of_year = ?', whereArgs: [dayOfYear], limit: 1);
    if (rows.isEmpty) return null;
    return jsonDecode(rows.first['data'] as String) as Map<String, dynamic>;
  }

  Future<List<Map<String, dynamic>>> listPeople({int limit = 200}) async {
    final db = await database;
    final rows = await db.query('people', orderBy: 'name COLLATE NOCASE ASC', limit: limit);
    return rows.map((r) => jsonDecode(r['data'] as String) as Map<String, dynamic>).toList();
  }

  Future<List<Map<String, dynamic>>> searchPeople(String query) async {
    final db = await database;
    final rows = await db.query('people', where: 'name LIKE ?', whereArgs: ['%$query%'], limit: 50);
    return rows.map((r) => jsonDecode(r['data'] as String) as Map<String, dynamic>).toList();
  }

  // --- Shahnameh ------------------------------------------------------------

  Future<void> upsertShahnamehSection(Map<String, dynamic> record) async {
    final db = await database;
    await db.insert(
      'shahnameh_sections',
      {
        'id': record['id'],
        'title': record['title'] ?? '',
        'sort_order': record['order'] ?? 0,
        'data': jsonEncode(record),
        'updated_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> listShahnamehSections() async {
    final db = await database;
    final rows = await db.query('shahnameh_sections', orderBy: 'sort_order ASC');
    return rows.map((r) => jsonDecode(r['data'] as String) as Map<String, dynamic>).toList();
  }

  Future<Map<String, dynamic>?> getShahnamehSection(String id) async {
    final db = await database;
    final rows = await db.query('shahnameh_sections', where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return null;
    return jsonDecode(rows.first['data'] as String) as Map<String, dynamic>;
  }

  Future<void> setReadingProgress(String sectionId, {required bool completed}) async {
    final db = await database;
    await db.insert(
      'reading_progress',
      {
        'section_id': sectionId,
        'completed': completed ? 1 : 0,
        'updated_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Set<String>> getCompletedSectionIds() async {
    final db = await database;
    final rows = await db.query('reading_progress', where: 'completed = 1');
    return rows.map((r) => r['section_id'] as String).toSet();
  }

  // --- Calendar ---------------------------------------------------------

  Future<void> upsertCalendarSystem(Map<String, dynamic> record) async {
    final db = await database;
    await db.insert(
      'calendar_systems',
      {
        'id': record['id'],
        'name': record['name'] ?? '',
        'data': jsonEncode(record),
        'updated_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> listCalendarSystems() async {
    final db = await database;
    final rows = await db.query('calendar_systems', orderBy: 'name ASC');
    return rows.map((r) => jsonDecode(r['data'] as String) as Map<String, dynamic>).toList();
  }

  Future<void> upsertCalendarEvent(Map<String, dynamic> record) async {
    final db = await database;
    await db.insert(
      'calendar_events',
      {
        'id': record['id'],
        'name': record['name'] ?? '',
        'calendar_system_id': record['calendarSystemId'] ?? '',
        'evidence_status': record['evidenceStatus'],
        'data': jsonEncode(record),
        'updated_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> listCalendarEvents({String? calendarSystemId}) async {
    final db = await database;
    final rows = calendarSystemId == null
        ? await db.query('calendar_events', orderBy: 'name ASC')
        : await db.query('calendar_events', where: 'calendar_system_id = ?', whereArgs: [calendarSystemId], orderBy: 'name ASC');
    return rows.map((r) => jsonDecode(r['data'] as String) as Map<String, dynamic>).toList();
  }

  Future<Map<String, dynamic>?> getCalendarEvent(String id) async {
    final db = await database;
    final rows = await db.query('calendar_events', where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return null;
    return jsonDecode(rows.first['data'] as String) as Map<String, dynamic>;
  }

  // --- Sources ------------------------------------------------------------

  Future<void> upsertSource(Map<String, dynamic> record) async {
    final db = await database;
    await db.insert(
      'sources',
      {
        'id': record['id'],
        'data': jsonEncode(record),
        'updated_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<String, dynamic>?> getSource(String id) async {
    final db = await database;
    final rows = await db.query('sources', where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return null;
    return jsonDecode(rows.first['data'] as String) as Map<String, dynamic>;
  }

  // --- Sync bookkeeping -----------------------------------------------------

  Future<int> getDatasetVersion(String dataset) async {
    final db = await database;
    final rows = await db.query('content_versions', where: 'dataset = ?', whereArgs: [dataset], limit: 1);
    if (rows.isEmpty) return 0;
    return rows.first['version'] as int;
  }

  Future<void> setDatasetVersion(String dataset, int version) async {
    final db = await database;
    await db.insert(
      'content_versions',
      {'dataset': dataset, 'version': version, 'updated_at': DateTime.now().toIso8601String()},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String?> getCachedMediaPath(String url) async {
    final db = await database;
    final rows = await db.query('cached_media', where: 'url = ?', whereArgs: [url], limit: 1);
    if (rows.isEmpty) return null;
    return rows.first['local_path'] as String;
  }

  Future<void> setCachedMediaPath(String url, String localPath, {int? sizeBytes}) async {
    final db = await database;
    await db.insert(
      'cached_media',
      {
        'url': url,
        'local_path': localPath,
        'size_bytes': sizeBytes,
        'downloaded_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // --- Storage / cache management (§9, §40) -------------------------------

  Future<int> countCachedMedia() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as c FROM cached_media');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Deletes every row in `cached_media` and returns the local file paths
  /// that were tracked, so the caller can also remove the files themselves.
  /// Does not touch the files — that's a deliberate separation between
  /// "forget what we downloaded" (this) and "delete the bytes" (caller).
  Future<List<String>> clearCachedMediaRecords() async {
    final db = await database;
    final rows = await db.query('cached_media', columns: ['local_path']);
    await db.delete('cached_media');
    return rows.map((r) => r['local_path'] as String).toList();
  }

  /// The on-disk size of the database file itself, in bytes. Returns null
  /// for an in-memory test database, where the concept doesn't apply.
  Future<int?> databaseFileSizeBytes() async {
    if (inMemoryForTests) return null;
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'javidan.db'));
    if (!await file.exists()) return null;
    return file.length();
  }

  // --- Supporters -----------------------------------------------------
  // Deliberately no amount column anywhere in this section — the archive
  // does not distinguish supporters by how much they gave.

  Future<void> upsertSupporter(Map<String, dynamic> record) async {
    final db = await database;
    await db.insert(
      'supporters',
      {
        'id': record['id'],
        'name': record['name'] ?? '',
        'joined_at': record['joinedAt'] ?? DateTime.now().toIso8601String(),
        'data': jsonEncode(record),
        'updated_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// A single page of supporters, most recent first, optionally filtered
  /// by a case-insensitive name search. This is the "infinite pages"
  /// mechanism — the UI calls this repeatedly with an increasing
  /// [offset] as the person scrolls, rather than loading the whole list
  /// at once.
  Future<List<Map<String, dynamic>>> listSupportersPage({
    required int limit,
    required int offset,
    String? searchQuery,
  }) async {
    final db = await database;
    final hasQuery = searchQuery != null && searchQuery.trim().isNotEmpty;
    final rows = await db.query(
      'supporters',
      where: hasQuery ? 'name LIKE ?' : null,
      whereArgs: hasQuery ? ['%${searchQuery.trim()}%'] : null,
      orderBy: 'joined_at DESC',
      limit: limit,
      offset: offset,
    );
    return rows.map((r) => jsonDecode(r['data'] as String) as Map<String, dynamic>).toList();
  }

  Future<int> countSupporters() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as c FROM supporters');
    return Sqflite.firstIntValue(result) ?? 0;
  }
}
