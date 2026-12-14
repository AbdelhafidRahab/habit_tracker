import 'package:drift/drift.dart';

import 'package:habit_tracker/core/database/app_database.dart';

/// Manages habit completion records for daily check-ins and history queries.
///
/// Dates are always normalized to midnight local time before storage so
/// that comparisons and unique constraints work on calendar days regardless
/// of the exact time the user taps "complete".
class CompletionRepository {
  CompletionRepository(this._db);

  final AppDatabase _db;

  /// Toggles the completion state for [habitId] on [date].
  ///
  /// Returns `true` if the habit is now marked complete (inserted),
  /// or `false` if the existing completion was removed (undo).
  Future<bool> toggleCompletion(int habitId, DateTime date) async {
    final day = _normalizeDate(date);

    final existing = await (_db.select(_db.completions)
          ..where(
              (c) => c.habitId.equals(habitId) & c.date.equals(day)))
        .getSingleOrNull();

    if (existing != null) {
      await (_db.delete(_db.completions)
            ..where((c) => c.id.equals(existing.id)))
          .go();
      return false;
    }

    await _db.into(_db.completions).insert(
          CompletionsCompanion.insert(habitId: habitId, date: day),
        );
    return true;
  }

  /// Watches all completions for a specific calendar [date].
  ///
  /// Used by the Today view to reactively show which habits are done.
  Stream<List<Completion>> watchCompletionsForDate(DateTime date) {
    final day = _normalizeDate(date);
    return (_db.select(_db.completions)..where((c) => c.date.equals(day)))
        .watch();
  }

  /// Watches the full completion history for [habitId], oldest first.
  Stream<List<Completion>> watchCompletionsForHabit(int habitId) {
    return (_db.select(_db.completions)
          ..where((c) => c.habitId.equals(habitId))
          ..orderBy([(c) => OrderingTerm.asc(c.date)]))
        .watch();
  }

  /// Watches all completion records across habits, oldest first.
  Stream<List<Completion>> watchAllCompletions() {
    return (_db.select(_db.completions)
          ..orderBy([(c) => OrderingTerm.asc(c.date)]))
        .watch();
  }

  /// Returns completions for a single habit within an inclusive date range.
  ///
  /// Useful for streak calculation and heatmap rendering.
  Future<List<Completion>> getCompletionsInRange(
    int habitId,
    DateTime start,
    DateTime end,
  ) {
    return (_db.select(_db.completions)
          ..where((c) =>
              c.habitId.equals(habitId) &
              c.date.isBiggerOrEqualValue(_normalizeDate(start)) &
              c.date.isSmallerOrEqualValue(_normalizeDate(end)))
          ..orderBy([(c) => OrderingTerm.asc(c.date)]))
        .get();
  }

  /// Strips time components to midnight for calendar-day consistency.
  DateTime _normalizeDate(DateTime date) =>
      DateTime(date.year, date.month, date.day);
}
