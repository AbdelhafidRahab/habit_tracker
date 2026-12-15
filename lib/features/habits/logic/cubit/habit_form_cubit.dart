import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:habit_tracker/core/global_fuctionality/data/models/app_preferences.dart';
import 'package:habit_tracker/core/icons/habit_icons.dart';
import 'package:habit_tracker/core/reminders/reminder_scheduler.dart';
import 'package:habit_tracker/core/theming/habit_palette.dart';
import 'package:habit_tracker/features/habits/data/models/schedule.dart';
import 'package:habit_tracker/features/habits/data/repos/habit_repository.dart';

part 'habit_form_state.dart';
part 'habit_form_cubit.freezed.dart';

/// Drives the create / edit habit form, including validation, optional
/// per-habit reminder configuration, and the archive, restore, and delete
/// actions available while editing.
class HabitFormCubit extends Cubit<HabitFormState> {
  HabitFormCubit(
    this._repository, {
    this._reminderScheduler = const NoopReminderScheduler(),
  }) : super(const HabitFormState());

  final HabitRepository _repository;
  final ReminderScheduler _reminderScheduler;

  /// Prepares the form. Pass a [habitId] to edit an existing habit, or omit
  /// it to create a new one.
  Future<void> load({int? habitId}) async {
    if (habitId == null) {
      emit(const HabitFormState(status: HabitFormStatus.ready));
      return;
    }

    try {
      final habit = await _repository.getHabitById(habitId);
      if (isClosed) return;
      if (habit == null) {
        emit(state.copyWith(status: HabitFormStatus.notFound));
        return;
      }
      emit(
        HabitFormState(
          status: HabitFormStatus.ready,
          habitId: habit.id,
          name: habit.name,
          iconName: habit.icon,
          color: habit.color,
          scheduleMask: habit.scheduleMask,
          reminderMinutes: habit.reminderMinutes,
          isArchived: habit.archivedAt != null,
        ),
      );
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      if (!isClosed) emit(state.copyWith(status: HabitFormStatus.notFound));
    }
  }

  void nameChanged(String name) => emit(state.copyWith(name: name));

  void iconChanged(String iconName) => emit(state.copyWith(iconName: iconName));

  void colorChanged(int color) => emit(state.copyWith(color: color));

  /// Replaces the whole weekly schedule, e.g. with a preset.
  void scheduleChanged(int mask) =>
      emit(state.copyWith(scheduleMask: mask & Schedule.everyDay));

  /// Flips a single day (1 = Monday … 7 = Sunday) in the schedule.
  void dayToggled(int weekday) =>
      scheduleChanged(state.scheduleMask ^ Schedule.fromDays([weekday]));

  /// Toggles the optional per-habit reminder, requesting OS permission when
  /// enabling. Returns `false` if notification permission was denied.
  Future<bool> setReminderEnabled(bool enabled) async {
    if (!enabled) {
      emit(state.copyWith(reminderMinutes: null));
      return true;
    }

    final granted = await _reminderScheduler.requestPermission();
    if (!granted) return false;
    if (!isClosed) {
      emit(
        state.copyWith(
          reminderMinutes: state.reminderMinutes ?? 9 * 60,
        ),
      );
    }
    return true;
  }

  /// Updates the reminder time (`0..1439` minutes since midnight).
  void reminderTimeChanged(int minutes) {
    if (!ReminderTime.isValid(minutes)) return;
    emit(state.copyWith(reminderMinutes: minutes));
  }

  /// Validates and persists the form. Invalid input only reveals errors.
  Future<void> save() async {
    if (state.isBusy) return;
    if (!state.isValid) {
      emit(state.copyWith(showValidation: true));
      return;
    }

    emit(state.copyWith(status: HabitFormStatus.saving, errorMessage: null));
    final name = state.name.trim();

    try {
      final habitId = state.habitId;
      if (habitId == null) {
        await _repository.createHabit(
          name: name,
          icon: state.iconName,
          color: state.color,
          scheduleMask: state.scheduleMask,
          reminderMinutes: state.reminderMinutes,
        );
      } else {
        await _repository.updateHabitDetails(
          habitId,
          name: name,
          icon: state.iconName,
          color: state.color,
          scheduleMask: state.scheduleMask,
          reminderMinutes: state.reminderMinutes,
        );
      }
      if (!isClosed) emit(state.copyWith(status: HabitFormStatus.saved));
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      _emitFailure('Could not save this habit. Please try again.');
    }
  }

  /// Archives the habit being edited.
  Future<void> archive() => _runLifecycleAction(
        _repository.archiveHabit,
        onSuccess: (state) => state.copyWith(status: HabitFormStatus.archived),
        failureMessage: 'Could not archive this habit.',
      );

  /// Restores the archived habit being edited and keeps the form open.
  Future<void> restore() => _runLifecycleAction(
        _repository.restoreHabit,
        onSuccess: (state) => state.copyWith(
          status: HabitFormStatus.ready,
          isArchived: false,
        ),
        failureMessage: 'Could not restore this habit.',
      );

  /// Permanently deletes the habit being edited and its history.
  Future<void> delete() => _runLifecycleAction(
        _repository.deleteHabit,
        onSuccess: (state) => state.copyWith(status: HabitFormStatus.deleted),
        failureMessage: 'Could not delete this habit.',
      );

  Future<void> _runLifecycleAction(
    Future<void> Function(int habitId) action, {
    required HabitFormState Function(HabitFormState state) onSuccess,
    required String failureMessage,
  }) async {
    final habitId = state.habitId;
    if (habitId == null || state.isBusy) return;

    emit(state.copyWith(status: HabitFormStatus.saving, errorMessage: null));
    try {
      await action(habitId);
      if (!isClosed) emit(onSuccess(state));
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      _emitFailure(failureMessage);
    }
  }

  void _emitFailure(String message) {
    if (isClosed) return;
    emit(
      state.copyWith(status: HabitFormStatus.failure, errorMessage: message),
    );
  }
}
