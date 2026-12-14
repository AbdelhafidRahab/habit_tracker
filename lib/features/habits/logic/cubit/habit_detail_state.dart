part of 'habit_detail_cubit.dart';

@freezed
sealed class HabitDetailState with _$HabitDetailState {
  const factory HabitDetailState.loading() = HabitDetailLoading;

  const factory HabitDetailState.loaded({
    required Habit habit,
    required HabitStats stats,
  }) = HabitDetailLoaded;

  const factory HabitDetailState.notFound() = HabitDetailNotFound;

  const factory HabitDetailState.failure(String message) = HabitDetailFailure;
}
