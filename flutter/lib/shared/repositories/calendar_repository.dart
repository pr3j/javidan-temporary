import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import '../../core/database/app_database.dart';
import '../models/calendar_event.dart';
import '../models/calendar_system.dart';

class CalendarRepository {
  CalendarRepository({AppDatabase? db}) : _db = db ?? AppDatabase.instance;

  final AppDatabase _db;

  Future<List<CalendarSystem>> listSystems() async {
    final rows = await _db.listCalendarSystems();
    return rows.map(CalendarSystem.fromJson).toList();
  }

  Future<CalendarSystem?> defaultSystem() async {
    final systems = await listSystems();
    if (systems.isEmpty) return null;
    return systems.firstWhere((s) => s.isDefault, orElse: () => systems.first);
  }

  Future<List<CalendarEvent>> listEvents({String? calendarSystemId}) async {
    final rows = await _db.listCalendarEvents(calendarSystemId: calendarSystemId);
    return rows.map(CalendarEvent.fromJson).toList();
  }

  Future<CalendarEvent?> getEvent(String id) async {
    final row = await _db.getCalendarEvent(id);
    return row == null ? null : CalendarEvent.fromJson(row);
  }

  Future<void> upsertSystems(Iterable<Map<String, dynamic>> records) async {
    for (final record in records) {
      await _db.upsertCalendarSystem(record);
    }
  }

  Future<void> upsertEvents(Iterable<Map<String, dynamic>> records) async {
    for (final record in records) {
      await _db.upsertCalendarEvent(record);
    }
  }

  Future<void> seedSampleIfEmpty() async {
    final existing = await _db.listCalendarSystems();
    if (existing.isNotEmpty) return;
    final raw = await rootBundle.loadString('assets/config/content_sources.json');
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final systems = (json['calendarSystems'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    final events = (json['calendarEvents'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    await upsertSystems(systems);
    await upsertEvents(events);
  }
}
