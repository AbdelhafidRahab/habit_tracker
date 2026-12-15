import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/features/habits/data/repos/habit_repository.dart';

void main() {
  test('migrates schema v1 database to v2 while preserving existing habits',
      () async {
    final raw = sql.sqlite3.openInMemory();

    // Exact v1 DDL (before reminder_minutes existed on habits).
    raw.execute('''
      CREATE TABLE habits (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        icon TEXT NOT NULL DEFAULT 'check_circle',
        color INTEGER NOT NULL DEFAULT 4279988814,
        schedule_mask INTEGER NOT NULL DEFAULT 127,
        archived_at INTEGER NULL,
        created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER))
      );
    ''');
    raw.execute('''
      CREATE TABLE completions (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        habit_id INTEGER NOT NULL REFERENCES habits (id),
        date INTEGER NOT NULL,
        completed_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)),
        UNIQUE(habit_id, date)
      );
    ''');
    raw.execute('''
      CREATE TABLE app_settings (
        "key" TEXT NOT NULL PRIMARY KEY,
        value TEXT NOT NULL
      );
    ''');
    raw.execute(
      "INSERT INTO habits (name, icon, color, schedule_mask, created_at) "
      "VALUES ('Morning walk', 'directions_walk', 4279988814, 127, 1797000000);",
    );
    raw.execute('PRAGMA user_version = 1;');

    final db = AppDatabase.forTesting(NativeDatabase.opened(raw));
    addTearDown(db.close);

    final repo = HabitRepository(db);
    final habits = await repo.getAllHabits();
    expect(habits, hasLength(1));
    expect(habits.single.name, 'Morning walk');
    expect(habits.single.reminderMinutes, isNull);

    await repo.updateHabitDetails(
      habits.single.id,
      name: 'Morning walk',
      icon: 'directions_walk',
      color: 0xFF1B7A4E,
      scheduleMask: 127,
      reminderMinutes: 8 * 60 + 30,
    );

    final updated = await repo.getHabitById(habits.single.id);
    expect(updated!.reminderMinutes, 510);
  });
}
