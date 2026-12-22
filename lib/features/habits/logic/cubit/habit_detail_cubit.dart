import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/core/global_fuctionality/data/models/app_preferences.dart';
import 'package:habit_tracker/core/global_fuctionality/data/repos/settings_repository.dart';
import 'package:habit_tracker/features/habits/data/models/habit_stats.dart';
import 'package:habit_tracker/features/habits/data/repos/completion_repository.dart';
import 'package:habit_tracker/features/habits/data/repos/habit_repository.dart';

part 'habit_detail_state.dart';
part 'habit_detail_cubit.freezed.dart';

/// Presents a single habit's streaks, completion rates, and 12-week calendar
/// heatmap, keeping every metric live as completions, habit details, or the
/// user's first-day-of-week preference change.
class HabitDetailCubit extends Cubit<HabitDetailState> {
  HabitDetailCubit(
    this._habitRepository,
    this._completionRepository, {
    this._settingsRepository,
    DateTime Function()? clock,
  })  : _clock = clock ?? DateTime.now,
        super(const HabitDetailState.loading());

  final HabitRepository _habitRepository;
  final CompletionRepository _completionRepository;
  final SettingsRepository? _settingsRepository;
  final DateTime Function() _clock;

  StreamSubscription<Habit?>? _habitSubscription;
  StreamSubscription<List<Completion>>? _completionsSubscription;
  StreamSubscription<String?>? _firstDaySubscription;

  int? _habitId;
  Habit? _habit;
  bool _hasHabitEmission = false;
  List<Completion>? _completions;
  int _firstDayOfWeek = WeekdayOrder.defaultFirstDay;

  /// Starts (or restarts) watching [habitId] and its completion history.
  void watchHabit(int habitId) {
    _habitId = habitId;
    _habit = null;
    _hasHabitEmission = false;
    _completions = null;

    _habitSubscription?.cancel();
    _completionsSubscription?.cancel();
    _firstDaySubscription?.cancel();

    _habitSubscription = _habitRepository.watchHabitById(habitId).listen(
      (habit) {
        _habit = habit;
        _hasHabitEmission = true;
        _emitIfReady();
      },
      onError: _onStreamError,
    );

    _completionsSubscription =
        _completionRepository.watchCompletionsForHabit(habitId).listen(
      (completions) {
        _completions = completions;
        _emitIfReady();
      },
      onError: _onStreamError,
    );

    final settingsRepo = _settingsRepository;
    if (settingsRepo != null) {
      _firstDaySubscription =
          settingsRepo.watch(SettingKeys.firstDayOfWeek).listen(
        (raw) {
          final parsed = int.tryParse(raw ?? '');
          _firstDayOfWeek = parsed != null &&
                  WeekdayOrder.supportedFirstDays.contains(parsed)
              ? parsed
              : WeekdayOrder.defaultFirstDay;
          _emitIfReady();
        },
        onError: _onStreamError,
      );
    }
  }

  /// Toggles today's completion for the watched habit.
  Future<bool> toggleTodayCompletion() => toggleCompletionForDate(_today());

  /// Toggles completion for [date] (`<= today`) so users can backfill missed
  /// check-ins or undo a past day directly from the heatmap.
  Future<bool> toggleCompletionForDate(DateTime date) async {
    final habitId = _habitId;
    if (habitId == null) return false;
    final normalized = StreakCalculator.normalizeDate(date);
    if (normalized.isAfter(_today())) return false;
    try {
      await _completionRepository.toggleCompletion(habitId, normalized);
      return true;
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      return false;
    }
  }

  /// Archives the watched habit.
  Future<bool> archive() => _perform(_habitRepository.archiveHabit);

  /// Restores the watched habit if archived.
  Future<bool> restore() => _perform(_habitRepository.restoreHabit);

  /// Permanently deletes the watched habit and its completion history.
  Future<bool> delete() => _perform(_habitRepository.deleteHabit);

  Future<bool> _perform(Future<void> Function(int id) action) async {
    final habitId = _habitId;
    if (habitId == null) return false;
    try {
      await action(habitId);
      return true;
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      return false;
    }
  }

  void _emitIfReady() {
    if (isClosed || !_hasHabitEmission) return;

    final habit = _habit;
    if (habit == null) {
      emit(const HabitDetailState.notFound());
      return;
    }

    final completions = _completions;
    if (completions == null) return;

    final completedDays = {
      for (final c in completions) StreakCalculator.normalizeDate(c.date),
    };
    final stats = StreakCalculator.computeHabitStats(
      habit: habit,
      completions: completions,
      today: _today(),
      firstDayOfWeek: _firstDayOfWeek,
    );
    emit(
      HabitDetailState.loaded(
        habit: habit,
        stats: stats,
        completedDays: completedDays,
      ),
    );
  }

  void _onStreamError(Object error, StackTrace stackTrace) {
    addError(error, stackTrace);
    if (!isClosed) {
      emit(const HabitDetailState.failure('Could not load habit history.'));
    }
  }

  DateTime _today() => StreakCalculator.normalizeDate(_clock());

  @override
  Future<void> close() async {
    await Future.wait([
      if (_habitSubscription != null) _habitSubscription!.cancel(),
      if (_completionsSubscription != null) _completionsSubscription!.cancel(),
      if (_firstDaySubscription != null) _firstDaySubscription!.cancel(),
    ]);
    return super.close();
  }
}
