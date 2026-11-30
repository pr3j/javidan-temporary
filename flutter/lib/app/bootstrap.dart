import 'package:flutter/widgets.dart';
import '../core/database/app_database.dart';
import '../shared/repositories/calendar_repository.dart';
import '../shared/repositories/person_repository.dart';
import '../shared/repositories/shahnameh_repository.dart';
import '../shared/repositories/source_repository.dart';

/// Runs before `runApp`. Opens the local database and — only if the device
/// has never synced before — seeds the small bundled demo dataset so the
/// very first launch (possibly offline) is never a blank shell (§47).
///
/// This does NOT perform a network sync. That happens separately via
/// `syncResultProvider`, watched from the home screen, so a slow or absent
/// network never blocks app startup.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppDatabase.instance.database;

  await Future.wait([
    PersonRepository().seedSampleIfEmpty(),
    ShahnamehRepository().seedSampleIfEmpty(),
    CalendarRepository().seedSampleIfEmpty(),
    SourceRepository().seedSampleIfEmpty(),
  ]);
}
