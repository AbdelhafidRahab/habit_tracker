import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/features/habits/data/models/habit_stats.dart';
import 'package:habit_tracker/features/habits/data/models/schedule.dart';
import 'package:habit_tracker/features/habits/data/repos/completion_repository.dart';
import 'package:habit_tracker/features/habits/data/repos/habit_repository.dart';

part 'today_state.dart';
part 'today_cubit.freezed.dart';

/// Presents the habits scheduled for the current day, their completion status,
/// live streak counts, and recent 7-day activity strips, and handles one-tap
/// check-ins.
class TodayCubit extends Cubit<TodayState> {
  TodayCubit(
    this._habitRepository,
    this._completionRepository, {
    DateTime Function()? clock,
  })  : _clock = clock ?? DateTime.now,
        super(const TodayState.loading());

  final HabitRepository _habitRepository;
  final CompletionRepository _completionRepository;
  final DateTime Function() _clock;

  StreamSubscription<List<Habit>>? _habitsSubscription;
  StreamSubscription<List<Completion>>? _completionsSubscription;

  DateTime? _date;
  List<Habit>? _habits;
  List<Completion>? _completions;

  /// Starts (or restarts) watching habits and completions for the current
  /// calendar day.
  void watchToday() {
    final today = _today();
    _date = today;
    _habits = null;
    _completions = null;

    _habitsSubscription?.cancel();
    _completionsSubscription?.cancel();

    _habitsSubscription = _habitRepository.watchActiveHabits().listen(
      (habits) {
        _habits = habits;
        _emitLoaded();
      },
      onError: _onStreamError,
    );
    _completionsSubscription =
        _completionRepository.watchAllCompletions().listen(
      (completions) {
        _completions = completions;
        _emitLoaded();
      },
      onError: _onStreamError,
    );
  }

  /// Reloads when the calendar day has changed since the last load, e.g.
  /// when the app returns to the foreground after midnight.
  void refreshIfDayChanged() {
    if (_date != _today()) watchToday();
  }

  /// Marks a habit complete for today, or undoes today's completion.
  ///
  /// Returns `false` if the operation failed.
  Future<bool> toggleCompletion(int habitId) async {
    try {
      await _completionRepository.toggleCompletion(habitId, _date ?? _today());
      return true;
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      return false;
    }
  }

  void _emitLoaded() {
    final date = _date;
    final habits = _habits;
    final completions = _completions;
    if (date == null || habits == null || completions == null || isClosed) {
      return;
    }

    final datesByHabit = <int, Set<DateTime>>{};
    for (final c in completions) {
      (datesByHabit[c.habitId] ??= <DateTime>{})
          .add(StreakCalculator.normalizeDate(c.date));
    }

    final scheduled = <TodayHabit>[];
    for (final habit in habits) {
      if (!Schedule.isScheduledOn(habit.scheduleMask, date.weekday)) continue;
      final days = datesByHabit[habit.id] ?? const <DateTime>{};
      final streaks = StreakCalculator.computeStreaks(
        scheduleMask: habit.scheduleMask,
        completionDates: days,
        today: date,
      );
      final recentDays = _buildRecentDays(habit, days, date);
      scheduled.add(
        TodayHabit(
          habit: habit,
          isCompleted: days.contains(date),
          currentStreak: streaks.current,
          recentDays: recentDays,
        ),
      );
    }

    emit(
      TodayState.loaded(
        date: date,
        habits: scheduled,
        hasActiveHabits: habits.isNotEmpty,
      ),
    );
  }

  /// Builds a rolling 30-day (1-month) history grid ending on [today].
  List<HabitHeatmapCell> _buildRecentDays(
    Habit habit,
    Set<DateTime> completedDays,
    DateTime today,
  ) {
    final createdDay = StreakCalculator.normalizeDate(habit.createdAt);
    return [
      for (var offset = -29; offset <= 0; offset++)
        _buildDayCell(
          date: StreakCalculator.addDays(today, offset),
          scheduleMask: habit.scheduleMask,
          completedDays: completedDays,
          createdDay: createdDay,
          today: today,
        ),
    ];
  }

  HabitHeatmapCell _buildDayCell({
    required DateTime date,
    required int scheduleMask,
    required Set<DateTime> completedDays,
    required DateTime createdDay,
    required DateTime today,
  }) {
    final isToday = date == today;
    if (completedDays.contains(date)) {
      return HabitHeatmapCell(
        date: date,
        state: HeatmapCellState.completed,
        isToday: isToday,
      );
    }
    if (date.isBefore(createdDay)) {
      return HabitHeatmapCell(
        date: date,
        state: HeatmapCellState.beforeCreation,
        isToday: isToday,
      );
    }
    final isScheduled = Schedule.isScheduledOn(scheduleMask, date.weekday);
    return HabitHeatmapCell(
      date: date,
      state: isScheduled
          ? HeatmapCellState.missed
          : HeatmapCellState.unscheduled,
      isToday: isToday,
    );
  }

  void _onStreamError(Object error, StackTrace stackTrace) {
    addError(error, stackTrace);
    if (!isClosed) {
      emit(const TodayState.failure("Could not load today's habits."));
    }
  }

  DateTime _today() => StreakCalculator.normalizeDate(_clock());

  @override
  Future<void> close() async {
    await Future.wait([
      if (_habitsSubscription != null) _habitsSubscription!.cancel(),
      if (_completionsSubscription != null) _completionsSubscription!.cancel(),
    ]);
    return super.close();
  }
}
