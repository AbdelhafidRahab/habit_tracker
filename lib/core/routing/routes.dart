/// Typed route paths for [go_router]. Single source of truth — no magic
/// strings in UI.
abstract final class AppRoutes {
  static const String splash = '/';
  static const String today = '/today';
  static const String habits = '/habits';
  static const String newHabit = '/habits/new';
  static const String archivedHabits = '/habits/archived';
  static const String editHabit = '/habits/:id/edit';

  /// Concrete path for editing the habit with [id].
  static String editHabitPath(int id) => '/habits/$id/edit';
}
