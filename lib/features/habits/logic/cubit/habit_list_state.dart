part of 'habit_list_cubit.dart';

@freezed
sealed class HabitListState with _$HabitListState {
  const factory HabitListState.loading() = HabitListLoading;

  const factory HabitListState.loaded(List<Habit> habits) = HabitListLoaded;

  const factory HabitListState.failure(String message) = HabitListFailure;
}
