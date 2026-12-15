import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'tables/completions_table.dart';
import 'tables/habits_table.dart';
import 'tables/settings_table.dart';

part 'app_database.g.dart';

/// Central Drift database for Habit Tracker.
///
/// All tables are registered here and code-generated into
/// `app_database.g.dart`. Run `dart run build_runner build` to regenerate.
@DriftDatabase(tables: [Habits, Completions, AppSettings])
class AppDatabase extends _$AppDatabase {
  /// Production constructor — opens (or creates) `habit_tracker.db`
  /// in the platform-specific documents directory on a background isolate.
  AppDatabase() : super(_openConnection());

  /// Test constructor — accepts any [QueryExecutor], typically
  /// `NativeDatabase.memory()` for fast in-memory unit tests.
  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.addColumn(habits, habits.reminderMinutes);
          }
        },
        beforeOpen: (details) async {
          // SQLite ships with foreign key enforcement disabled.
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  static QueryExecutor _openConnection() {
    return LazyDatabase(() async {
      final dir = await getApplicationDocumentsDirectory();
      final file = File(p.join(dir.path, 'habit_tracker.db'));
      return NativeDatabase.createInBackground(file);
    });
  }
}
