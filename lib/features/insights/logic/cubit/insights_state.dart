part of 'insights_cubit.dart';

@freezed
sealed class InsightsState with _$InsightsState {
  const factory InsightsState.loading() = InsightsLoading;

  const factory InsightsState.loaded({
    required AggregateInsights insights,
    required bool hasActiveHabits,
  }) = InsightsLoaded;

  const factory InsightsState.failure(String message) = InsightsFailure;
}
