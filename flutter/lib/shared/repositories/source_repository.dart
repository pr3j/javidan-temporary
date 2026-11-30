import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import '../../core/database/app_database.dart';
import '../models/source.dart';

class SourceRepository {
  SourceRepository({AppDatabase? db}) : _db = db ?? AppDatabase.instance;

  final AppDatabase _db;

  Future<Source?> getById(String id) async {
    final row = await _db.getSource(id);
    return row == null ? null : Source.fromJson(row);
  }

  Future<List<Source>> getMany(Iterable<String> ids) async {
    final results = <Source>[];
    for (final id in ids) {
      final source = await getById(id);
      if (source != null) results.add(source);
    }
    return results;
  }

  Future<void> upsertAll(Iterable<Map<String, dynamic>> records) async {
    for (final record in records) {
      await _db.upsertSource(record);
    }
  }

  Future<void> seedSampleIfEmpty() async {
    final raw = await rootBundle.loadString('assets/config/content_sources.json');
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final sources = (json['sources'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    await upsertAll(sources);
  }
}
