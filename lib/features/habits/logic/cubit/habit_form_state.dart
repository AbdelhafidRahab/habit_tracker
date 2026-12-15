part of 'habit_form_cubit.dart';

/// Lifecycle of the habit form.
enum HabitFormStatus {
  /// Loading the habit being edited.
  loading,

  /// Ready for input.
  ready,

  /// A save or lifecycle action is in flight.
  saving,

  /// The habit was created or updated.
  saved,

  /// The habit was archived.
  archived,

  /// The habit was permanently deleted.
  deleted,

  /// The requested habit does not exist (or could not be loaded).
  notFound,

  /// The last action failed; the form remains editable.
  failure,
}

@freezed
abstract class HabitFormState with _$HabitFormState {
  const HabitFormState._();

  const factory HabitFormState({
    @Default(HabitFormStatus.loading) HabitFormStatus status,

    /// Id of the habit being edited, or `null` when creating a new habit.
    int? habitId,
    @Default('') String name,
    @Default(HabitIcons.defaultName) String iconName,
    @Default(HabitPalette.defaultColor) int color,
    @Default(Schedule.everyDay) int scheduleMask,

    /// Minutes since midnight (`0..1439`), or `null` if reminder is off.
    int? reminderMinutes,
    @Default(false) bool isArchived,

    /// Whether validation errors should be shown (set after a save attempt).
    @Default(false) bool showValidation,
    String? errorMessage,
  }) = _HabitFormState;

  /// Maximum habit name length, matching the database constraint.
  static const int maxNameLength = 100;

  bool get isEditing => habitId != null;

  bool get hasReminder => reminderMinutes != null;

  bool get isBusy =>
      status == HabitFormStatus.loading || status == HabitFormStatus.saving;

  String? get nameError {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'Give your habit a name.';
    if (trimmed.length > maxNameLength) {
      return 'Keep the name under $maxNameLength characters.';
    }
    return null;
  }

  String? get scheduleError =>
      scheduleMask == 0 ? 'Pick at least one day.' : null;

  bool get isValid => nameError == null && scheduleError == null;
}
