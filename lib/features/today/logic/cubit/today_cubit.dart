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

  DateTime? _todayDate;
  DateTime? _selectedDate;
  List<Habit>? _habits;
  List<Completion>? _completions;

  /// Real calendar date for today according to the cubit's clock.
  DateTime get todayDate => _todayDate ?? _today();

  /// Whether the cubit is currently showing today rather than a past day.
  bool get isViewingToday => (_selectedDate ?? todayDate) == todayDate;

  /// Starts (or restarts) watching habits and completions for the current
  /// calendar day.
  void watchToday() {
    final today = _today();
    _todayDate = today;
    _selectedDate = today;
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
    final nowToday = _today();
    if (_todayDate == nowToday) return;
    final wasOnToday = _selectedDate == null || _selectedDate == _todayDate;
    _todayDate = nowToday;
    if (wasOnToday) {
      _selectedDate = nowToday;
    }
    _emitLoaded();
  }

  /// Switches the view to [date] (clamped to no later than today) so the user
  /// can review or check off habits for previous days.
  void selectDate(DateTime date) {
    final today = _today();
    _todayDate = today;
    final normalized = StreakCalculator.normalizeDate(date);
    _selectedDate = normalized.isAfter(today) ? today : normalized;
    _emitLoaded();
  }

  /// Navigates one calendar day backward.
  void previousDay() {
    final current = _selectedDate ?? _today();
    selectDate(StreakCalculator.addDays(current, -1));
  }

  /// Navigates one calendar day forward, stopping at today.
  void nextDay() {
    final current = _selectedDate ?? _today();
    selectDate(StreakCalculator.addDays(current, 1));
  }

  /// Returns to the current calendar day.
  void goToToday() => selectDate(_today());

  /// Marks a habit complete for the currently selected date, or undoes its
  /// completion on that date.
  ///
  /// Returns `false` if the operation failed.
  Future<bool> toggleCompletion(int habitId) =>
      toggleCompletionForDate(habitId, _selectedDate ?? _today());

  /// Marks [habitId] complete for [date] (`<= today`), or undoes its
  /// completion on that date.
  Future<bool> toggleCompletionForDate(int habitId, DateTime date) async {
    final today = _today();
    final targetDate = StreakCalculator.normalizeDate(date);
    if (targetDate.isAfter(today)) return false;
    try {
      await _completionRepository.toggleCompletion(habitId, targetDate);
      return true;
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      return false;
    }
  }

  void _emitLoaded() {
    final today = _todayDate;
    final selectedDate = _selectedDate;
    final habits = _habits;
    final completions = _completions;
    if (today == null ||
        selectedDate == null ||
        habits == null ||
        completions == null ||
        isClosed) {
      return;
    }

    final datesByHabit = <int, Set<DateTime>>{};
    for (final c in completions) {
      (datesByHabit[c.habitId] ??= <DateTime>{})
          .add(StreakCalculator.normalizeDate(c.date));
    }

    final scheduled = <TodayHabit>[];
    for (final habit in habits) {
      if (!Schedule.isScheduledOn(habit.scheduleMask, selectedDate.weekday)) {
        continue;
      }
      final days = datesByHabit[habit.id] ?? const <DateTime>{};
      final streaks = StreakCalculator.computeStreaks(
        scheduleMask: habit.scheduleMask,
        completionDates: days,
        today: today,
      );
      final recentDays = _buildRecentDays(habit, days, today);
      scheduled.add(
        TodayHabit(
          habit: habit,
          isCompleted: days.contains(selectedDate),
          currentStreak: streaks.current,
          recentDays: recentDays,
        ),
      );
    }

    emit(
      TodayState.loaded(
        date: selectedDate,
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
