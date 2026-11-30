import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import '../../core/database/app_database.dart';
import '../models/shahnameh_section.dart';

class ShahnamehRepository {
  ShahnamehRepository({AppDatabase? db}) : _db = db ?? AppDatabase.instance;

  final AppDatabase _db;

  Future<List<ShahnamehSection>> listSections() async {
    final rows = await _db.listShahnamehSections();
    return rows.map(ShahnamehSection.fromJson).toList();
  }

  Future<ShahnamehSection?> getSection(String id) async {
    final row = await _db.getShahnamehSection(id);
    return row == null ? null : ShahnamehSection.fromJson(row);
  }

  Future<Set<String>> completedSectionIds() => _db.getCompletedSectionIds();

  Future<void> markCompleted(String sectionId, {bool completed = true}) =>
      _db.setReadingProgress(sectionId, completed: completed);

  /// "Today's reading" = the first not-yet-completed section in order.
  /// When everything is complete, returns null so the UI can show a
  /// respectful "you are caught up" state rather than looping silently.
  Future<ShahnamehSection?> nextUpSection() async {
    final sections = await listSections();
    if (sections.isEmpty) return null;
    final completed = await completedSectionIds();
    for (final section in sections) {
      if (!completed.contains(section.id)) return section;
    }
    return null;
  }

  Future<void> upsertAll(Iterable<Map<String, dynamic>> records) async {
    for (final record in records) {
      await _db.upsertShahnamehSection(record);
    }
  }

  Future<void> seedSampleIfEmpty() async {
    final existing = await _db.listShahnamehSections();
    if (existing.isNotEmpty) return;
    final raw = await rootBundle.loadString('assets/config/content_sources.json');
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final sections = (json['shahnameh'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    await upsertAll(sections);
  }
}
