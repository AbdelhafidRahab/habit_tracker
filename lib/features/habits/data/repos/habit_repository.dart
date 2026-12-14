import 'package:drift/drift.dart';

import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/core/icons/habit_icons.dart';
import 'package:habit_tracker/core/theming/habit_palette.dart';
import 'package:habit_tracker/features/habits/data/models/schedule.dart';

/// Provides CRUD operations for habits.
///
/// All query methods that return [Stream]s are reactive — they automatically
/// re-emit when the underlying data changes (inserts, updates, deletes).
class HabitRepository {
  HabitRepository(this._db);

  final AppDatabase _db;

  /// Watches all active (non-archived) habits, oldest first.
  Stream<List<Habit>> watchActiveHabits() {
    return (_db.select(_db.habits)
          ..where((h) => h.archivedAt.isNull())
          ..orderBy([
            (h) => OrderingTerm.asc(h.createdAt),
            (h) => OrderingTerm.asc(h.id),
          ]))
        .watch();
  }

  /// Watches archived habits, oldest first.
  Stream<List<Habit>> watchArchivedHabits() {
    return (_db.select(_db.habits)
          ..where((h) => h.archivedAt.isNotNull())
          ..orderBy([
            (h) => OrderingTerm.asc(h.createdAt),
            (h) => OrderingTerm.asc(h.id),
          ]))
        .watch();
  }

  /// Watches all habits including archived ones.
  Stream<List<Habit>> watchAllHabits() {
    return (_db.select(_db.habits)
          ..orderBy([
            (h) => OrderingTerm.asc(h.createdAt),
            (h) => OrderingTerm.asc(h.id),
          ]))
        .watch();
  }

  /// Returns a single habit by [id], or `null` if not found.
  Future<Habit?> getHabitById(int id) {
    return (_db.select(_db.habits)..where((h) => h.id.equals(id)))
        .getSingleOrNull();
  }

  /// Reactively watches a single habit by [id], emitting `null` if deleted.
  Stream<Habit?> watchHabitById(int id) {
    return (_db.select(_db.habits)..where((h) => h.id.equals(id)))
        .watchSingleOrNull();
  }

  /// Creates a new habit and returns its generated id.
  Future<int> createHabit({
    required String name,
    String icon = HabitIcons.defaultName,
    int color = HabitPalette.defaultColor,
    int scheduleMask = Schedule.everyDay,
  }) {
    return _db.into(_db.habits).insert(
          HabitsCompanion.insert(
            name: name,
            icon: Value(icon),
            color: Value(color),
            scheduleMask: Value(scheduleMask),
          ),
        );
  }

  /// Updates the user-editable details of an existing habit.
  ///
  /// Lifecycle fields ([Habit.archivedAt], [Habit.createdAt]) are untouched.
  Future<void> updateHabitDetails(
    int habitId, {
    required String name,
    required String icon,
    required int color,
    required int scheduleMask,
  }) {
    return (_db.update(_db.habits)..where((h) => h.id.equals(habitId))).write(
      HabitsCompanion(
        name: Value(name),
        icon: Value(icon),
        color: Value(color),
        scheduleMask: Value(scheduleMask),
      ),
    );
  }

  /// Soft-deletes a habit by setting [Habit.archivedAt] to now.
  ///
  /// Archived habits disappear from daily views but keep their history.
  Future<void> archiveHabit(int habitId) {
    return (_db.update(_db.habits)..where((h) => h.id.equals(habitId)))
        .write(HabitsCompanion(archivedAt: Value(DateTime.now())));
  }

  /// Clears [Habit.archivedAt], making the habit active again.
  Future<void> restoreHabit(int habitId) {
    return (_db.update(_db.habits)..where((h) => h.id.equals(habitId)))
        .write(const HabitsCompanion(archivedAt: Value(null)));
  }

  /// Permanently removes a habit and all of its completion records.
  Future<void> deleteHabit(int habitId) {
    return _db.transaction(() async {
      await (_db.delete(_db.completions)
            ..where((c) => c.habitId.equals(habitId)))
          .go();
      await (_db.delete(_db.habits)..where((h) => h.id.equals(habitId))).go();
    });
  }
}
