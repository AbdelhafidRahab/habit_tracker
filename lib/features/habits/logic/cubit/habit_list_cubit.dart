import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/features/habits/data/repos/habit_repository.dart';

part 'habit_list_state.dart';
part 'habit_list_cubit.freezed.dart';

/// Which subset of habits a [HabitListCubit] presents.
enum HabitListFilter { active, archived }

/// Presents a live list of habits and the lifecycle actions available on
/// them (archive, restore, permanent delete).
class HabitListCubit extends Cubit<HabitListState> {
  HabitListCubit(this._repository, {required this.filter})
      : super(const HabitListState.loading());

  final HabitRepository _repository;
  final HabitListFilter filter;

  StreamSubscription<List<Habit>>? _subscription;

  /// Starts (or restarts) watching the habits matching [filter].
  void watchHabits() {
    _subscription?.cancel();
    final habits = switch (filter) {
      HabitListFilter.active => _repository.watchActiveHabits(),
      HabitListFilter.archived => _repository.watchArchivedHabits(),
    };
    _subscription = habits.listen(
      (habits) {
        if (!isClosed) emit(HabitListState.loaded(habits));
      },
      onError: (Object error, StackTrace stackTrace) {
        addError(error, stackTrace);
        if (!isClosed) {
          emit(const HabitListState.failure('Could not load your habits.'));
        }
      },
    );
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
    await _subscription?.cancel();
    return super.close();
  }
}
