import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/core/global_fuctionality/data/models/app_preferences.dart';
import 'package:habit_tracker/core/global_fuctionality/data/repos/settings_repository.dart';
import 'package:habit_tracker/features/habits/data/models/habit_stats.dart';
import 'package:habit_tracker/features/habits/data/repos/completion_repository.dart';
import 'package:habit_tracker/features/habits/data/repos/habit_repository.dart';

part 'insights_state.dart';
part 'insights_cubit.freezed.dart';

/// Computes reactive completion-rate insights (7 / 30 / 90 days), an overall
/// 12-week activity heatmap, and per-habit streak rankings across all active
/// habits.
class InsightsCubit extends Cubit<InsightsState> {
  InsightsCubit(
    this._habitRepository,
    this._completionRepository, {
    this._settingsRepository,
    DateTime Function()? clock,
  })  : _clock = clock ?? DateTime.now,
        super(const InsightsState.loading());

  final HabitRepository _habitRepository;
  final CompletionRepository _completionRepository;
  final SettingsRepository? _settingsRepository;
  final DateTime Function() _clock;

  StreamSubscription<List<Habit>>? _habitsSubscription;
  StreamSubscription<List<Completion>>? _completionsSubscription;
  StreamSubscription<String?>? _firstDaySubscription;

  DateTime? _date;
  List<Habit>? _activeHabits;
  List<Completion>? _completions;
  int _firstDayOfWeek = DateTime.monday;

  /// Starts (or restarts) watching active habits and completions.
  void watchInsights() {
    _date = _today();
    _activeHabits = null;
    _completions = null;

    _habitsSubscription?.cancel();
    _completionsSubscription?.cancel();
    _firstDaySubscription?.cancel();

    _habitsSubscription = _habitRepository.watchActiveHabits().listen(
      (habits) {
        _activeHabits = habits;
        _emitIfReady();
      },
      onError: _onStreamError,
    );

    _completionsSubscription =
        _completionRepository.watchAllCompletions().listen(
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
              : DateTime.monday;
          _emitIfReady();
        },
        onError: _onStreamError,
      );
    }
  }

  /// Recomputes metrics if the calendar day changed while the app was
  /// backgrounded.
  void refreshIfDayChanged() {
    if (_date != _today()) {
      _date = _today();
      _emitIfReady();
    }
  }

  void _emitIfReady() {
    final date = _date;
    final habits = _activeHabits;
    final completions = _completions;
    if (date == null || habits == null || completions == null || isClosed) {
      return;
    }

    final insights = StreakCalculator.computeAggregateInsights(
      activeHabits: habits,
      completions: completions,
      today: date,
      firstDayOfWeek: _firstDayOfWeek,
    );

    emit(
      InsightsState.loaded(
        insights: insights,
        hasActiveHabits: habits.isNotEmpty,
      ),
    );
  }

  void _onStreamError(Object error, StackTrace stackTrace) {
    addError(error, stackTrace);
    if (!isClosed) {
      emit(const InsightsState.failure('Could not load insights.'));
    }
  }

  DateTime _today() => StreakCalculator.normalizeDate(_clock());

  @override
  Future<void> close() async {
    await Future.wait([
      if (_habitsSubscription != null) _habitsSubscription!.cancel(),
      if (_completionsSubscription != null) _completionsSubscription!.cancel(),
      if (_firstDaySubscription != null) _firstDaySubscription!.cancel(),
    ]);
    return super.close();
  }
}
