import 'package:drift/drift.dart';

import 'package:habit_tracker/core/database/app_database.dart';

/// Provides CRUD operations for habits.
///
/// All query methods that return [Stream]s are reactive — they automatically
/// re-emit when the underlying data changes (inserts, updates, deletes).
class HabitRepository {
  HabitRepository(this._db);

  final AppDatabase _db;

  /// Watches all active (non-archived) habits, ordered by creation date.
  Stream<List<Habit>> watchActiveHabits() {
    return (_db.select(_db.habits)
          ..where((h) => h.archivedAt.isNull())
          ..orderBy([(h) => OrderingTerm.asc(h.createdAt)]))
        .watch();
  }

  /// Watches all habits including archived ones.
  Stream<List<Habit>> watchAllHabits() {
    return (_db.select(_db.habits)
          ..orderBy([(h) => OrderingTerm.asc(h.createdAt)]))
        .watch();
  }

  /// Returns a single habit by [id], or `null` if not found.
  Future<Habit?> getHabitById(int id) {
    return (_db.select(_db.habits)..where((h) => h.id.equals(id)))
        .getSingleOrNull();
  }

  /// Creates a new habit and returns its generated row id.
  Future<int> createHabit(HabitsCompanion habit) {
    return _db.into(_db.habits).insert(habit);
  }

  /// Replaces all columns of an existing habit. Returns `true` if a row was
  /// affected.
  Future<bool> updateHabit(Habit habit) {
    return _db.update(_db.habits).replace(habit);
  }

  /// Soft-deletes a habit by setting [Habits.archivedAt] to now.
  Future<void> archiveHabit(int habitId) {
    return (_db.update(_db.habits)..where((h) => h.id.equals(habitId)))
        .write(HabitsCompanion(archivedAt: Value(DateTime.now())));
  }

  /// Clears [Habits.archivedAt], making the habit active again.
  Future<void> restoreHabit(int habitId) {
    return (_db.update(_db.habits)..where((h) => h.id.equals(habitId)))
        .write(const HabitsCompanion(archivedAt: Value(null)));
  }

  /// Permanently removes a habit and all of its completion records.
  Future<void> deleteHabit(int habitId) async {
    await (_db.delete(_db.completions)
          ..where((c) => c.habitId.equals(habitId)))
        .go();
    await (_db.delete(_db.habits)..where((h) => h.id.equals(habitId))).go();
  }
}
