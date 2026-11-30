import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import '../../core/database/app_database.dart';
import '../../core/utils/date_utils.dart';
import '../models/person.dart';

/// Local-first access to people (§10). The UI never queries AppDatabase or
/// ContentApi directly — it goes through this repository.
class PersonRepository {
  PersonRepository({AppDatabase? db}) : _db = db ?? AppDatabase.instance;

  final AppDatabase _db;

  /// The person for today's Gregorian day-of-year, if the archive has one.
  /// Returns null rather than fabricating a person — the home screen must
  /// render a designed empty state for that case, not invent content.
  Future<Person?> getToday() async {
    final row = await _db.getPersonForDayOfYear(JavidanDateUtils.gregorianDayOfYear());
    return row == null ? null : Person.fromJson(row);
  }

  Future<Person?> getById(String id) async {
    final row = await _db.getPerson(id);
    return row == null ? null : Person.fromJson(row);
  }

  Future<List<Person>> list({int limit = 200}) async {
    final rows = await _db.listPeople(limit: limit);
    return rows.map(Person.fromJson).toList();
  }

  Future<List<Person>> search(String query) async {
    if (query.trim().isEmpty) return [];
    final rows = await _db.searchPeople(query.trim());
    return rows.map(Person.fromJson).toList();
  }

  /// Called by the sync engine after downloading a fresh 'people' dataset.
  Future<void> upsertAll(Iterable<Map<String, dynamic>> records) async {
    for (final record in records) {
      await _db.upsertPerson(record);
    }
  }

  /// First-run convenience: if the local archive is completely empty (no
  /// sync has ever happened, e.g. first launch offline), seed the small
  /// bundled demo dataset so the app is never a blank shell (§47).
  Future<void> seedSampleIfEmpty() async {
    final existing = await _db.listPeople(limit: 1);
    if (existing.isNotEmpty) return;
    final raw = await rootBundle.loadString('assets/config/content_sources.json');
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final people = (json['people'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    await upsertAll(people);
  }
}
