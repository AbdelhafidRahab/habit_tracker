/// Shared validation regex helpers.
abstract final class AppRegex {
  static final RegExp email = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  static final RegExp nonEmpty = RegExp(r'\S');

  /// Habit name: 1–64 printable characters (no leading/trailing-only spaces).
  static final RegExp habitName = RegExp(r'^.{1,64}$');

  static bool isValidEmail(String value) => email.hasMatch(value.trim());

  static bool isValidHabitName(String value) =>
      habitName.hasMatch(value.trim());
}
