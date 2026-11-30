import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:javidan/core/database/app_database.dart';
import 'package:javidan/core/networking/connectivity_checker.dart';
import 'package:javidan/core/networking/content_api.dart';
import 'package:javidan/features/sync/sync_service.dart';
import 'package:javidan/shared/repositories/calendar_repository.dart';
import 'package:javidan/shared/repositories/person_repository.dart';
import 'package:javidan/shared/repositories/shahnameh_repository.dart';
import 'package:javidan/shared/repositories/source_repository.dart';

/// A scriptable stand-in for the real Dio-backed ContentApi. Lets tests
/// assert exactly what the sync engine asked for without touching the
/// network — see ContentApiBase in lib/core/networking/content_api.dart.
class _FakeContentApi implements ContentApiBase {
  _FakeContentApi({required this.manifest, this.contentLists = const {}});

  final Map<String, dynamic> manifest;
  final Map<String, List<Map<String, dynamic>>> contentLists;
  int manifestCallCount = 0;

  @override
  Future<Map<String, dynamic>> fetchManifest() async {
    manifestCallCount++;
    return manifest;
  }

  @override
  Future<Map<String, dynamic>> fetchContent(String relativePath) async => throw UnimplementedError();

  @override
  Future<List<Map<String, dynamic>>> fetchContentList(String relativeIndexPath) async {
    // Real path shape: 'content/<dataset>/index.json' — see _indexPathFor.
    final dataset = relativeIndexPath.split('/')[1];
    return contentLists[dataset] ?? [];
  }
}

class _FakeConnectivity implements ConnectivityChecker {
  _FakeConnectivity({this.offline = false});
  final bool offline;

  @override
  Future<bool> get isOffline async => offline;
}

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late AppDatabase db;
  setUp(() {
    db = AppDatabase(inMemoryForTests: true);
  });

  test('returns offline status without calling the network at all', () async {
    final api = _FakeContentApi(manifest: {});
    final sync = SyncService(api: api, db: db, connectivity: _FakeConnectivity(offline: true));

    final result = await sync.sync();

    expect(result.status, SyncStatus.offline);
    expect(api.manifestCallCount, 0);
  });

  test('reports up-to-date when local versions already match the manifest', () async {
    await db.setDatasetVersion('people', 8);
    final api = _FakeContentApi(
      manifest: {
        'schema_version': 1,
        'content_version': 8,
        'datasets': {'people': 8},
      },
    );
    final sync = SyncService(api: api, db: db, connectivity: _FakeConnectivity());

    final result = await sync.sync();

    expect(result.status, SyncStatus.upToDate);
  });

  test('downloads and persists a changed dataset, then records the new version', () async {
    final api = _FakeContentApi(
      manifest: {
        'schema_version': 1,
        'content_version': 9,
        'datasets': {'people': 9},
      },
      contentLists: {
        'people': [
          {'id': 'p1', 'name': 'Synced Person', 'evidenceStatus': 'attested'},
        ],
      },
    );
    final personRepo = PersonRepository(db: db);
    final sync = SyncService(
      api: api,
      db: db,
      connectivity: _FakeConnectivity(),
      people: personRepo,
      shahnameh: ShahnamehRepository(db: db),
      calendar: CalendarRepository(db: db),
      sources: SourceRepository(db: db),
    );

    final result = await sync.sync();

    expect(result.status, SyncStatus.updated);
    expect(result.datasetsUpdated, contains('people'));
    expect(await db.getDatasetVersion('people'), 9);

    final person = await personRepo.getById('p1');
    expect(person?.name.pick('en'), 'Synced Person');
  });

  test('only downloads datasets whose version actually changed', () async {
    await db.setDatasetVersion('people', 5);
    final api = _FakeContentApi(
      manifest: {
        'schema_version': 1,
        'content_version': 6,
        'datasets': {'people': 5, 'shahnameh': 3},
      },
      contentLists: {
        'shahnameh': [
          {'id': 's1', 'title': 'A section', 'order': 1},
        ],
      },
    );
    final sync = SyncService(api: api, db: db, connectivity: _FakeConnectivity());

    final result = await sync.sync();

    expect(result.datasetsUpdated, ['shahnameh']);
    expect(result.datasetsUpdated, isNot(contains('people')));
  });

  test('reports incompatible when the manifest schema is newer than this build supports', () async {
    final api = _FakeContentApi(
      manifest: {
        'schema_version': 99,
        'content_version': 1,
        'datasets': {'people': 1},
      },
    );
    final sync = SyncService(api: api, db: db, connectivity: _FakeConnectivity());

    final result = await sync.sync();

    expect(result.status, SyncStatus.incompatible);
  });

  test('skips a record that is missing a stable id rather than crashing', () async {
    final api = _FakeContentApi(
      manifest: {
        'schema_version': 1,
        'content_version': 2,
        'datasets': {'people': 2},
      },
      contentLists: {
        'people': [
          {'name': 'No id on this record'},
        ],
      },
    );
    final personRepo = PersonRepository(db: db);
    final sync = SyncService(api: api, db: db, connectivity: _FakeConnectivity(), people: personRepo);

    final result = await sync.sync();

    expect(result.status, SyncStatus.updated); // dataset "succeeded" — it just persisted zero records
    expect(await personRepo.list(), isEmpty);
  });

  test('an unrecognized dataset name is skipped gracefully, not crashed on', () async {
    final api = _FakeContentApi(
      manifest: {
        'schema_version': 1,
        'content_version': 1,
        'datasets': {'some_future_dataset': 1},
      },
    );
    final sync = SyncService(api: api, db: db, connectivity: _FakeConnectivity());

    final result = await sync.sync();

    expect(result.status, SyncStatus.failed);
    expect(result.datasetsUpdated, isEmpty);
  });
}
