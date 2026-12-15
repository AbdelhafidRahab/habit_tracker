import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:habit_tracker/core/global_fuctionality/data/models/app_preferences.dart';
import 'package:habit_tracker/core/global_fuctionality/data/repos/settings_repository.dart';
import 'package:habit_tracker/core/reminders/reminder_scheduler.dart';

/// App-wide cubit exposing reactive [AppPreferences] (theme mode, accent color,
/// first day of week, and daily reminder configuration).
class AppPreferencesCubit extends Cubit<AppPreferences> {
  AppPreferencesCubit(
    this._settingsRepository, {
    this._reminderScheduler = const NoopReminderScheduler(),
  }) : super(const AppPreferences());

  final SettingsRepository _settingsRepository;
  final ReminderScheduler _reminderScheduler;

  StreamSubscription<Map<String, String>>? _subscription;

  /// Begins watching persisted settings reactively.
  void watchPreferences() {
    _subscription?.cancel();
    _subscription = _settingsRepository.watchAll().listen(
      (raw) {
        if (!isClosed) emit(AppPreferences.fromMap(raw));
      },
      onError: addError,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) {
    return _settingsRepository.set(
      SettingKeys.themeMode,
      AppPreferences.encodeThemeMode(mode),
    );
  }

  Future<void> setAccentColor(int argb) {
    return _settingsRepository.set(SettingKeys.accentColor, '$argb');
  }

  Future<void> setFirstDayOfWeek(int weekday) {
    return _settingsRepository.set(SettingKeys.firstDayOfWeek, '$weekday');
  }

  /// Enables or disables the global daily reminder.
  ///
  /// Requests OS notification permission when enabling; returns `false` if the
  /// OS denied permission (in which case the setting remains disabled).
  Future<bool> setDailyReminderEnabled(bool enabled) async {
    if (enabled) {
      final granted = await _reminderScheduler.requestPermission();
      if (!granted) return false;
      await _settingsRepository.set(SettingKeys.dailyReminderEnabled, 'true');
      await _safeScheduleDaily(state.dailyReminderMinutes);
      return true;
    }

    await _settingsRepository.set(SettingKeys.dailyReminderEnabled, 'false');
    await _safeCancelDaily();
    return true;
  }

  /// Updates the global daily reminder time (`0..1439` minutes from midnight).
  Future<void> setDailyReminderMinutes(int minutes) async {
    await _settingsRepository.set(
      SettingKeys.dailyReminderMinutes,
      '$minutes',
    );
    final isEnabled = state.dailyReminderEnabled ||
        await _settingsRepository.get(SettingKeys.dailyReminderEnabled) ==
            'true';
    if (isEnabled) {
      await _safeScheduleDaily(minutes);
    }
  }

  Future<void> _safeScheduleDaily(int minutes) async {
    try {
      await _reminderScheduler.scheduleDailyOverview(minutes: minutes);
    } catch (error, stackTrace) {
      addError(error, stackTrace);
    }
  }

  Future<void> _safeCancelDaily() async {
    try {
      await _reminderScheduler.cancelDailyOverview();
    } catch (error, stackTrace) {
      addError(error, stackTrace);
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
