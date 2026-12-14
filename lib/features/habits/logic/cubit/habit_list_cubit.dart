import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/features/habits/data/models/habit_stats.dart';
import 'package:habit_tracker/features/habits/data/repos/completion_repository.dart';
import 'package:habit_tracker/features/habits/data/repos/habit_repository.dart';

part 'habit_list_state.dart';
part 'habit_list_cubit.freezed.dart';

/// Which subset of habits a [HabitListCubit] presents.
enum HabitListFilter { active, archived }

/// Presents a live list of habits (alongside their current streaks when a
/// [CompletionRepository] is supplied) and the lifecycle actions available on
/// them (archive, restore, permanent delete).
class HabitListCubit extends Cubit<HabitListState> {
  HabitListCubit(
    this._repository, {
    required this.filter,
    this._completionRepository,
    DateTime Function()? clock,
  })  : _clock = clock ?? DateTime.now,
        super(const HabitListState.loading());

  final HabitRepository _repository;
  final CompletionRepository? _completionRepository;
  final DateTime Function() _clock;
  final HabitListFilter filter;

  StreamSubscription<List<Habit>>? _habitsSubscription;
  StreamSubscription<List<Completion>>? _completionsSubscription;

  List<Habit>? _habits;
  List<Completion>? _completions;

  /// Starts (or restarts) watching the habits matching [filter].
  void watchHabits() {
    _habitsSubscription?.cancel();
    _completionsSubscription?.cancel();

    _habits = null;
    _completions = _completionRepository == null ? const <Completion>[] : null;

    final habitsStream = switch (filter) {
      HabitListFilter.active => _repository.watchActiveHabits(),
      HabitListFilter.archived => _repository.watchArchivedHabits(),
    };

    _habitsSubscription = habitsStream.listen(
      (habits) {
        _habits = habits;
        _emitIfReady();
      },
      onError: _onStreamError,
    );

    final completionRepo = _completionRepository;
    if (completionRepo != null) {
      _completionsSubscription = completionRepo.watchAllCompletions().listen(
        (completions) {
          _completions = completions;
          _emitIfReady();
        },
        onError: _onStreamError,
      );
    }
  }

  /// Archives a habit. Returns `false` if the operation failed.
  Future<bool> archive(int habitId) =>
      _perform(() => _repository.archiveHabit(habitId));

  /// Restores an archived habit. Returns `false` if the operation failed.
  Future<bool> restore(int habitId) =>
      _perform(() => _repository.restoreHabit(habitId));

  /// Permanently deletes a habit and its history. Returns `false` if the
  /// operation failed.
  Future<bool> delete(int habitId) =>
      _perform(() => _repository.deleteHabit(habitId));

  void _emitIfReady() {
    final habits = _habits;
    final completions = _completions;
    if (habits == null || completions == null || isClosed) return;

    final streaksByHabitId = <int, int>{};
    if (_completionRepository != null && habits.isNotEmpty) {
      final today = StreakCalculator.normalizeDate(_clock());
      final datesByHabit = <int, Set<DateTime>>{};
      for (final c in completions) {
        (datesByHabit[c.habitId] ??= <DateTime>{})
            .add(StreakCalculator.normalizeDate(c.date));
      }
      for (final habit in habits) {
        final days = datesByHabit[habit.id] ?? const <DateTime>{};
        streaksByHabitId[habit.id] = StreakCalculator.computeStreaks(
          scheduleMask: habit.scheduleMask,
          completionDates: days,
          today: today,
        ).current;
      }
    }

    emit(
      HabitListState.loaded(
        habits,
        streaksByHabitId: streaksByHabitId,
      ),
    );
  }

  void _onStreamError(Object error, StackTrace stackTrace) {
    addError(error, stackTrace);
    if (!isClosed) {
      emit(const HabitListState.failure('Could not load your habits.'));
    }
  }

  Future<bool> _perform(Future<void> Function() action) async {
    try {
      await action();
      return true;
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      return false;
    }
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
