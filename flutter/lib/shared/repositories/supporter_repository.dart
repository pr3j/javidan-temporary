import '../../core/database/app_database.dart';
import '../models/supporter.dart';

/// Deliberately has no seed/demo data (see seedSampleIfEmpty elsewhere in
/// this codebase for the pattern this intentionally does NOT follow):
/// inventing placeholder supporter names, even clearly marked as demo
/// content, would risk reading as fabricated social proof on a donation
/// page. The Supporters screen shows a genuine empty state instead until
/// real supporters exist.
class SupporterRepository {
  SupporterRepository({AppDatabase? db}) : _db = db ?? AppDatabase.instance;

  final AppDatabase _db;

  Future<List<Supporter>> page({required int offset, int limit = 30, String? query}) async {
    final rows = await _db.listSupportersPage(limit: limit, offset: offset, searchQuery: query);
    return rows.map(Supporter.fromJson).toList();
  }

  Future<int> count() => _db.countSupporters();

  Future<void> upsertAll(Iterable<Map<String, dynamic>> records) async {
    for (final record in records) {
      await _db.upsertSupporter(record);
    }
  }
}
