import 'dart:async';
import '../../core/config/env.dart';
import '../../core/database/app_database.dart';
import '../../core/networking/connectivity_checker.dart';
import '../../core/networking/content_api.dart';
import '../../shared/models/content_manifest.dart';
import '../../shared/repositories/calendar_repository.dart';
import '../../shared/repositories/person_repository.dart';
import '../../shared/repositories/shahnameh_repository.dart';
import '../../shared/repositories/source_repository.dart';
import '../../shared/repositories/supporter_repository.dart';

enum SyncStatus { upToDate, updated, offline, incompatible, failed }

class SyncResult {
  const SyncResult(this.status, {this.datasetsUpdated = const [], this.message});
  final SyncStatus status;
  final List<String> datasetsUpdated;
  final String? message;
}

/// The synchronization layer described in §33-35.
///
/// Responsibilities: fetch the manifest, diff it against locally recorded
/// dataset versions, pull only what changed, validate it, and persist it
/// through the repositories. The UI never talks to ContentApi directly —
/// it calls `SyncService.sync()` and renders the result.
///
/// This is a REAL implementation, not a stub — but it necessarily assumes
/// a plausible shape for the remote archive (one index file per dataset,
/// e.g. `content/people/index.json` returning a JSON array of full
/// records) since the production content host doesn't exist yet. Adjust
/// `_indexPathFor` if the eventual archive uses a different layout —
/// that's the only place this assumption lives.
class SyncService {
  SyncService({
    ContentApiBase? api,
    AppDatabase? db,
    ConnectivityChecker? connectivity,
    PersonRepository? people,
    ShahnamehRepository? shahnameh,
    CalendarRepository? calendar,
    SourceRepository? sources,
    SupporterRepository? supporters,
  })  : _api = api ?? ContentApi(),
        _db = db ?? AppDatabase.instance,
        _connectivity = connectivity ?? const RealConnectivityChecker(),
        _people = people ?? PersonRepository(),
        _shahnameh = shahnameh ?? ShahnamehRepository(),
        _calendar = calendar ?? CalendarRepository(),
        _sources = sources ?? SourceRepository(),
        _supporters = supporters ?? SupporterRepository();

  final ContentApiBase _api;
  final AppDatabase _db;
  final ConnectivityChecker _connectivity;
  final PersonRepository _people;
  final ShahnamehRepository _shahnameh;
  final CalendarRepository _calendar;
  final SourceRepository _sources;
  final SupporterRepository _supporters;

  bool _syncing = false;

  Future<SyncResult> sync() async {
    if (_syncing) return const SyncResult(SyncStatus.failed, message: 'Sync already in progress');
    _syncing = true;
    try {
      if (await _connectivity.isOffline) {
        return const SyncResult(SyncStatus.offline);
      }

      final manifest = await _withRetry(() => _api.fetchManifest());
      final parsed = ContentManifest.fromJson(manifest);

      if (parsed.schemaVersion > Env.supportedSchemaVersion) {
        return const SyncResult(
          SyncStatus.incompatible,
          message: 'This archive requires a newer version of Javidan.',
        );
      }

      final localVersions = <String, int>{
        for (final dataset in parsed.datasets.keys) dataset: await _db.getDatasetVersion(dataset),
      };
      final changed = parsed.changedSince(localVersions);

      if (changed.isEmpty) {
        return const SyncResult(SyncStatus.upToDate);
      }

      final updatedDatasets = <String>[];
      for (final entry in changed.entries) {
        final ok = await _syncDataset(entry.key);
        if (ok) {
          await _db.setDatasetVersion(entry.key, entry.value);
          updatedDatasets.add(entry.key);
        }
      }

      return SyncResult(
        updatedDatasets.isEmpty ? SyncStatus.failed : SyncStatus.updated,
        datasetsUpdated: updatedDatasets,
      );
    } on ContentApiFailure catch (e) {
      return SyncResult(
        e.reason == ContentApiFailureReason.offline ? SyncStatus.offline : SyncStatus.failed,
        message: e.debugMessage,
      );
    } finally {
      _syncing = false;
    }
  }

  Future<bool> _syncDataset(String dataset) async {
    try {
      final records = await _api.fetchContentList(_indexPathFor(dataset));
      final valid = records.where(_isValidRecord).toList();

      switch (dataset) {
        case 'people':
          await _people.upsertAll(valid);
          return true;
        case 'shahnameh':
          await _shahnameh.upsertAll(valid);
          return true;
        case 'calendar':
          // Calendar dataset carries both systems and events; records are
          // distinguished by a `recordType` field per the content schema.
          await _calendar.upsertSystems(valid.where((r) => r['recordType'] == 'system'));
          await _calendar.upsertEvents(valid.where((r) => r['recordType'] == 'event'));
          return true;
        case 'sources':
          await _sources.upsertAll(valid);
          return true;
        case 'supporters':
          await _supporters.upsertAll(valid);
          return true;
        default:
          // Unknown dataset name — content archive has grown ahead of this
          // app build. Skip gracefully rather than crash (§35).
          return false;
      }
    } on ContentApiFailure {
      return false;
    }
  }

  String _indexPathFor(String dataset) => 'content/$dataset/index.json';

  /// Minimal content validation (§35). Every record must at least have a
  /// stable id — beyond that, per-field validation happens in each model's
  /// fromJson, which is written to tolerate missing optional fields.
  bool _isValidRecord(Map<String, dynamic> record) => record['id'] is String && (record['id'] as String).isNotEmpty;

  Future<T> _withRetry<T>(Future<T> Function() action) async {
    var attempt = 0;
    while (true) {
      try {
        return await action();
      } on ContentApiFailure catch (e) {
        attempt++;
        if (attempt >= Env.syncMaxRetries || e.reason == ContentApiFailureReason.offline) rethrow;
        await Future<void>.delayed(Env.syncRetryBackoff * attempt);
      }
    }
  }
}
