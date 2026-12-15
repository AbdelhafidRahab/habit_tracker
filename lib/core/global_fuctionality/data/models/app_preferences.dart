import 'package:flutter/material.dart';

import 'package:habit_tracker/core/theming/styles.dart';

/// Canonical keys persisted in the `app_settings` table.
abstract final class SettingKeys {
  static const String themeMode = 'theme_mode';
  static const String accentColor = 'accent_color';
  static const String firstDayOfWeek = 'first_day_of_week';
  static const String dailyReminderEnabled = 'daily_reminder_enabled';
  static const String dailyReminderMinutes = 'daily_reminder_minutes';
}

/// Utilities for formatting and converting local reminder times stored as
/// minutes since midnight (`0..1439`).
abstract final class ReminderTime {
  /// Default daily reminder time: 8:00 PM (`20 * 60`).
  static const int defaultMinutes = 20 * 60;

  static bool isValid(int minutes) => minutes >= 0 && minutes < 24 * 60;

  static TimeOfDay toTimeOfDay(int minutes) => TimeOfDay(
        hour: (minutes ~/ 60).clamp(0, 23),
        minute: (minutes % 60).clamp(0, 59),
      );

  static int fromTimeOfDay(TimeOfDay time) => time.hour * 60 + time.minute;

  /// Formats [minutes] as a 12-hour clock string (e.g. `8:00 PM`, `9:05 AM`).
  static String format(int minutes) {
    final hour24 = (minutes ~/ 60).clamp(0, 23);
    final minute = (minutes % 60).clamp(0, 59);
    final period = hour24 >= 12 ? 'PM' : 'AM';
    final hour12 = switch (hour24 % 12) {
      0 => 12,
      final h => h,
    };
    final paddedMinute = minute.toString().padLeft(2, '0');
    return '$hour12:$paddedMinute $period';
  }
}

/// Utilities for ordering weekdays relative to the user's chosen first day of
/// the week (`1` = Monday … `7` = Sunday).
abstract final class WeekdayOrder {
  static const List<int> supportedFirstDays = [
    DateTime.monday,
    DateTime.sunday,
    DateTime.saturday,
  ];

  static const List<String> _initials = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  static const List<String> _fullNames = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  /// Returns the 7 [DateTime] weekday values (`1..7`) starting at
  /// [firstDayOfWeek].
  static List<int> ordered(int firstDayOfWeek) {
    final normalized =
        (firstDayOfWeek >= 1 && firstDayOfWeek <= 7) ? firstDayOfWeek : 1;
    return [
      for (var i = 0; i < 7; i++) ((normalized - 1 + i) % 7) + 1,
    ];
  }

  /// Single-letter weekday initial (`'M'`, `'T'`, …).
  static String initial(int weekday) => _initials[(weekday - 1) % 7];

  /// Full English weekday name (`'Monday'`, …).
  static String fullName(int weekday) => _fullNames[(weekday - 1) % 7];

  /// Offset (`0..6`) of [weekday] from [firstDayOfWeek].
  static int offsetFromStart(int weekday, int firstDayOfWeek) =>
      (weekday - firstDayOfWeek + 7) % 7;
}

/// Immutable snapshot of user preferences backed by `app_settings`.
final class AppPreferences {
  const AppPreferences({
    this.themeMode = ThemeMode.system,
    this.accentColor = AppTheme.defaultAccent,
    this.firstDayOfWeek = DateTime.monday,
    this.dailyReminderEnabled = false,
    this.dailyReminderMinutes = ReminderTime.defaultMinutes,
  });

  final ThemeMode themeMode;
  final int accentColor;
  final int firstDayOfWeek;
  final bool dailyReminderEnabled;
  final int dailyReminderMinutes;

  /// Parses preferences from a raw settings map, falling back to safe defaults
  /// for any unset or malformed entry.
  factory AppPreferences.fromMap(Map<String, String> raw) {
    final mode = switch (raw[SettingKeys.themeMode]) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };

    final parsedAccent = int.tryParse(raw[SettingKeys.accentColor] ?? '');
    final accent =
        parsedAccent != null && AppTheme.accentChoices.contains(parsedAccent)
            ? parsedAccent
            : AppTheme.defaultAccent;

    final parsedFirstDay = int.tryParse(raw[SettingKeys.firstDayOfWeek] ?? '');
    final firstDay = parsedFirstDay != null &&
            WeekdayOrder.supportedFirstDays.contains(parsedFirstDay)
        ? parsedFirstDay
        : DateTime.monday;

    final reminderEnabled = raw[SettingKeys.dailyReminderEnabled] == 'true';

    final parsedMinutes =
        int.tryParse(raw[SettingKeys.dailyReminderMinutes] ?? '');
    final reminderMinutes =
        parsedMinutes != null && ReminderTime.isValid(parsedMinutes)
            ? parsedMinutes
            : ReminderTime.defaultMinutes;

    return AppPreferences(
      themeMode: mode,
      accentColor: accent,
      firstDayOfWeek: firstDay,
      dailyReminderEnabled: reminderEnabled,
      dailyReminderMinutes: reminderMinutes,
    );
  }

  static String encodeThemeMode(ThemeMode mode) => switch (mode) {
        ThemeMode.light => 'light',
        ThemeMode.dark => 'dark',
        ThemeMode.system => 'system',
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppPreferences &&
          other.themeMode == themeMode &&
          other.accentColor == accentColor &&
          other.firstDayOfWeek == firstDayOfWeek &&
          other.dailyReminderEnabled == dailyReminderEnabled &&
          other.dailyReminderMinutes == dailyReminderMinutes;

  @override
  int get hashCode => Object.hash(
        themeMode,
        accentColor,
        firstDayOfWeek,
        dailyReminderEnabled,
        dailyReminderMinutes,
      );
}
