import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:habit_tracker/core/global_fuctionality/data/models/app_preferences.dart';
import 'package:habit_tracker/core/global_fuctionality/data/repos/settings_repository.dart';

/// App-wide cubit exposing reactive [AppPreferences] (theme mode, first day of
/// week, and weekend days).
class AppPreferencesCubit extends Cubit<AppPreferences> {
  AppPreferencesCubit(this._settingsRepository)
      : super(const AppPreferences());

  final SettingsRepository _settingsRepository;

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

  Future<void> setFirstDayOfWeek(int weekday) {
    return _settingsRepository.set(SettingKeys.firstDayOfWeek, '$weekday');
  }

  /// Updates the configured weekend days bitmask (`1..126`, keeping at least
  /// one weekend day and one weekday).
  Future<void> setWeekendMask(int mask) {
    if (mask <= 0 || mask >= 0x7F) return Future<void>.value();
    return _settingsRepository.set(SettingKeys.weekendMask, '$mask');
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
