import 'package:drift/drift.dart';

import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/core/icons/habit_icons.dart';
import 'package:habit_tracker/core/reminders/reminder_scheduler.dart';
import 'package:habit_tracker/core/theming/habit_palette.dart';
import 'package:habit_tracker/features/habits/data/models/schedule.dart';

/// Provides CRUD operations for habits.
///
/// All query methods that return [Stream]s are reactive — they automatically
/// re-emit when the underlying data changes (inserts, updates, deletes).
class HabitRepository {
  HabitRepository(
    this._db, {
    this._reminderScheduler = const NoopReminderScheduler(),
  });

  final AppDatabase _db;
  final ReminderScheduler _reminderScheduler;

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

  /// Returns all habits (active and archived), oldest first.
  Future<List<Habit>> getAllHabits() {
    return (_db.select(_db.habits)
          ..orderBy([
            (h) => OrderingTerm.asc(h.createdAt),
            (h) => OrderingTerm.asc(h.id),
          ]))
        .get();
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
    int? reminderMinutes,
  }) async {
    final id = await _db.into(_db.habits).insert(
          HabitsCompanion.insert(
            name: name,
            icon: Value(icon),
            color: Value(color),
            scheduleMask: Value(scheduleMask),
            reminderMinutes: Value(reminderMinutes),
          ),
        );
    await _syncReminderForId(id);
    return id;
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
    int? reminderMinutes,
  }) async {
    await (_db.update(_db.habits)..where((h) => h.id.equals(habitId))).write(
      HabitsCompanion(
        name: Value(name),
        icon: Value(icon),
        color: Value(color),
        scheduleMask: Value(scheduleMask),
        reminderMinutes: Value(reminderMinutes),
      ),
    );
    await _syncReminderForId(habitId);
  }

  /// Soft-deletes a habit by setting [Habit.archivedAt] to now.
  ///
  /// Archived habits disappear from daily views and cancel active reminders
  /// while keeping their completion history.
  Future<void> archiveHabit(int habitId) async {
    await (_db.update(_db.habits)..where((h) => h.id.equals(habitId)))
        .write(HabitsCompanion(archivedAt: Value(DateTime.now())));
    await _safeCancelReminder(habitId);
  }

  /// Clears [Habit.archivedAt], making the habit active again.
  Future<void> restoreHabit(int habitId) async {
    await (_db.update(_db.habits)..where((h) => h.id.equals(habitId)))
        .write(const HabitsCompanion(archivedAt: Value(null)));
    await _syncReminderForId(habitId);
  }

  /// Permanently removes a habit and all of its completion records.
  Future<void> deleteHabit(int habitId) async {
    await _db.transaction(() async {
      await (_db.delete(_db.completions)
            ..where((c) => c.habitId.equals(habitId)))
          .go();
      await (_db.delete(_db.habits)..where((h) => h.id.equals(habitId))).go();
    });
    await _safeCancelReminder(habitId);
  }

  Future<void> _syncReminderForId(int habitId) async {
    try {
      final habit = await getHabitById(habitId);
      if (habit != null) {
        await _reminderScheduler.syncHabitReminder(habit);
      }
    } catch (_) {
      // Reminder scheduling failures must never block database writes.
    }
  }

  Future<void> _safeCancelReminder(int habitId) async {
    try {
      await _reminderScheduler.cancelHabitReminder(habitId);
    } catch (_) {
      // Ignore notification plugin errors after database mutation succeeds.
    }
  }
}
