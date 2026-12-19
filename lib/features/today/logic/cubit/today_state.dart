part of 'today_cubit.dart';

/// A habit scheduled for today together with its completion status, live
/// current streak, and recent 7-day history strip.
@freezed
abstract class TodayHabit with _$TodayHabit {
  const factory TodayHabit({
    required Habit habit,
    required bool isCompleted,
    @Default(0) int currentStreak,
    @Default(<HabitHeatmapCell>[]) List<HabitHeatmapCell> recentDays,
  }) = _TodayHabit;
}

@freezed
sealed class TodayState with _$TodayState {
  const factory TodayState.loading() = TodayLoading;

  /// [habits] contains only habits scheduled on [date]. [hasActiveHabits]
  /// distinguishes "no habits yet" from "nothing scheduled today".
  const factory TodayState.loaded({
    required DateTime date,
    required List<TodayHabit> habits,
    required bool hasActiveHabits,
  }) = TodayLoaded;

  const factory TodayState.failure(String message) = TodayFailure;
}
