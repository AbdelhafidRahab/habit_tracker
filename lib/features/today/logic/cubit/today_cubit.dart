import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/features/habits/data/models/schedule.dart';
import 'package:habit_tracker/features/habits/data/repos/completion_repository.dart';
import 'package:habit_tracker/features/habits/data/repos/habit_repository.dart';

part 'today_state.dart';
part 'today_cubit.freezed.dart';

/// Presents the habits scheduled for the current day and their completion
/// status, and handles one-tap check-ins.
///
/// Combines two reactive sources — active habits and today's completions —
/// so the view updates automatically whenever either changes.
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
  Set<int>? _completedHabitIds;

  /// Starts (or restarts) watching habits and completions for the current
  /// calendar day.
  void watchToday() {
    final today = _today();
    _date = today;
    _habits = null;
    _completedHabitIds = null;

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
        _completionRepository.watchCompletionsForDate(today).listen(
      (completions) {
        _completedHabitIds = {for (final c in completions) c.habitId};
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
    final completed = _completedHabitIds;
    if (date == null || habits == null || completed == null || isClosed) {
      return;
    }

    final scheduled = [
      for (final habit in habits)
        if (Schedule.isScheduledOn(habit.scheduleMask, date.weekday))
          TodayHabit(habit: habit, isCompleted: completed.contains(habit.id)),
    ];

    emit(
      TodayState.loaded(
        date: date,
        habits: scheduled,
        hasActiveHabits: habits.isNotEmpty,
      ),
    );
  }

  void _onStreamError(Object error, StackTrace stackTrace) {
    addError(error, stackTrace);
    if (!isClosed) {
      emit(const TodayState.failure("Could not load today's habits."));
    }
  }

  DateTime _today() {
    final now = _clock();
    return DateTime(now.year, now.month, now.day);
  }

  @override
  Future<void> close() async {
    await Future.wait([
      if (_habitsSubscription != null) _habitsSubscription!.cancel(),
      if (_completionsSubscription != null) _completionsSubscription!.cancel(),
    ]);
    return super.close();
  }
}
