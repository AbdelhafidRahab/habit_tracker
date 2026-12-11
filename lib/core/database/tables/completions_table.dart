import 'package:drift/drift.dart';

import 'habits_table.dart';

/// Records the completion of a habit on a specific calendar day.
///
/// Each habit can have at most one completion per calendar day, enforced
/// by a unique constraint on ([habitId], [date]).
class Completions extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Foreign key to the parent habit.
  IntColumn get habitId => integer().references(Habits, #id)();

  /// Calendar day, normalized to midnight local time.
  DateTimeColumn get date => dateTime()();

  /// Exact timestamp when the user marked the habit complete.
  DateTimeColumn get completedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column>> get uniqueKeys => [
        {habitId, date},
      ];
}
