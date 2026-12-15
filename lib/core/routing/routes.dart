/// Typed route paths for [go_router]. Single source of truth — no magic
/// strings in UI.
abstract final class AppRoutes {
  static const String splash = '/';
  static const String today = '/today';
  static const String habits = '/habits';
  static const String insights = '/insights';
  static const String settings = '/settings';
  static const String newHabit = '/habits/new';
  static const String archivedHabits = '/habits/archived';
  static const String habitDetail = '/habits/:id';
  static const String editHabit = '/habits/:id/edit';

  /// Concrete path for viewing streaks and history of the habit with [id].
  static String habitDetailPath(int id) => '/habits/$id';

  /// Concrete path for editing the habit with [id].
  static String editHabitPath(int id) => '/habits/$id/edit';
}
